import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/result/cancel_signal.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/market/data/market_dtos.dart';
import 'package:adrianobank/features/market/data/market_local_datasource.dart';
import 'package:adrianobank/features/market/data/market_remote_datasource.dart';
import 'package:adrianobank/features/market/data/market_repository_impl.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/preferences/data/shared_preferences_repository.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/transactions/data/ledger_dtos.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fakes.dart';
import '../../helpers/ledgers.dart';

class _Remote extends Mock implements MarketRemoteDataSource {}

/// Formato observado na API real (valores fictícios).
const _price = {
  'bitcoin': {
    'brl': 337487.46,
    'brl_24h_change': 3.2384175646377895,
    'last_updated_at': 1796143437,
  },
  'ethereum': {'brl': 9371, 'last_updated_at': 1796143437},
};

void main() {
  group('QuotesDto', () {
    test('converte sem perder precisão; segundos viram UTC', () {
      final quotes = QuotesDto.parse(_price);
      expect(quotes, hasLength(2));
      expect(quotes.first.price, Decimal.parse('337487.46'));
      expect(quotes.first.updatedAt.year, 2026);
      expect(quotes.first.updatedAt.isUtc, isTrue);
      expect(quotes.last.change24h, isNull);
    });

    test('notação científica', () {
      final quotes = QuotesDto.parse({
        'solana': {'brl': 1e-7, 'last_updated_at': 1},
      });
      expect(quotes.single.price, Decimal.parse('0.0000001'));
    });

    test('ativo inválido é ignorado; nenhum válido é erro', () {
      expect(
        QuotesDto.parse({
          ..._price,
          'solana': {'brl': null},
        }),
        hasLength(2),
      );
      for (final bad in [
        null,
        <Object?>[],
        <String, Object?>{},
        {
          'bitcoin': {'brl': -1, 'last_updated_at': 1},
        },
        {
          'bitcoin': {'brl': 0, 'last_updated_at': 1},
        },
      ]) {
        expect(() => QuotesDto.parse(bad), throwsFormatException);
      }
    });

    test('ida e volta do cache é exata', () {
      final quotes = QuotesDto.parse(_price);
      expect(QuotesDto.parse(QuotesDto.toJson(quotes)), quotes);
    });
  });

  group('HistoryDto', () {
    test('milissegundos, ordena e descarta ponto inválido', () {
      final points = HistoryDto.parse({
        'prices': [
          [1793664000000, 2.5],
          [1793577600000, 1],
          [1, null],
          'x',
          [1],
        ],
      });
      expect(points.map((p) => '${p.price}'), ['1', '2.5']);
      expect(points.first.time.year, 2026);
      expect(HistoryDto.parse(HistoryDto.toJson(points)), points);
    });

    test('vazio é erro', () {
      expect(
        () => HistoryDto.parse({'prices': <Object?>[]}),
        throwsFormatException,
      );
    });
  });

  group('CoinGeckoDataSource', () {
    test('uma chamada cobre todos os ativos', () async {
      final h = ClientHarness((_) => json(_price));
      final result = await CoinGeckoDataSource(h.client).quotes();
      expect(result.failureOrNull, isNull);
      final uri = h.adapter.requests.single.uri;
      expect(uri.path, '/simple/price');
      expect(uri.queryParameters['ids'], 'bitcoin,ethereum,solana');
      expect(uri.queryParameters['vs_currencies'], 'brl');
      expect(uri.queryParameters.keys, isNot(contains('x_cg_demo_api_key')));
    });

    test('histórico usa o endpoint do ativo', () async {
      final h = ClientHarness(
        (_) => json({
          'prices': [
            [1, 1],
          ],
        }),
      );
      await CoinGeckoDataSource(h.client).history(CryptoAsset.solana);
      expect(h.adapter.requests.single.uri.path, '/coins/solana/market_chart');
    });

    test('corpo inesperado e falha de rede', () async {
      expect(
        (await CoinGeckoDataSource(
          ClientHarness((_) => json('x')).client,
        ).quotes()).failureOrNull,
        const InvalidDataFailure(),
      );
      expect(
        (await CoinGeckoDataSource(
          ClientHarness((_) => json({}, status: 401)).client,
        ).quotes()).failureOrNull,
        const UnauthorizedFailure(),
      );
    });
  });

  group('MarketRepository', () {
    late AppDatabase db;
    late MarketLocalDataSource local;
    late _Remote remote;
    late FakeClock clock;
    late MarketRepositoryImpl repository;
    final quotes = QuotesDto.parse(_price);

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      local = MarketLocalDataSource(db);
      remote = _Remote();
      clock = FakeClock();
      repository = MarketRepositoryImpl(remote, local, clock);
      when(() => remote.quotes()).thenAnswer((_) async => Ok(quotes));
    });
    tearDown(() => db.close());

    Future<Cached<List<Quote>>?> load({bool force = false}) async =>
        (await repository.quotes(force: force)).fold((v) => v, (_) => null);
    void pass(Duration time) => clock.now = clock.now.add(time);
    void verifyCalls(int count) => verify(() => remote.quotes()).called(count);

    test('dentro de 5 min usa o cache', () async {
      await load();
      pass(const Duration(minutes: 4, seconds: 59));
      expect((await load())!.isStale, isFalse);
      verifyCalls(1);
    });

    test('vencido busca de novo', () async {
      await load();
      pass(const Duration(minutes: 5));
      await load();
      verifyCalls(2);
    });

    test('atualização manual respeita 30 s', () async {
      await load();
      pass(const Duration(seconds: 29));
      await load(force: true);
      verifyCalls(1);
      pass(const Duration(seconds: 1));
      await load(force: true);
      verifyCalls(1);
    });

    test('relógio que volta no tempo não congela o cache', () async {
      await load();
      pass(const Duration(days: -1));
      await load();
      verifyCalls(2);
    });

    test('falha com cache devolve dado sinalizado', () async {
      await load();
      final fetchedAt = clock.now;
      pass(const Duration(hours: 1));
      when(() => remote.quotes())
          .thenAnswer((_) async => const Err(RateLimitFailure()));
      final result = (await load())!;
      expect(result.isStale, isTrue);
      expect(result.fetchedAt, fetchedAt);
      expect(result.value, quotes);
    });

    test('falha sem cache é erro', () async {
      when(() => remote.quotes())
          .thenAnswer((_) async => const Err(NetworkFailure()));
      expect((await repository.quotes()).failureOrNull, const NetworkFailure());
    });

    test('cache ilegível é ignorado', () async {
      await db
          .into(db.marketCaches)
          .insert(
            MarketCachesCompanion.insert(
              key: 'quotes',
              payload: '{quebrado',
              fetchedAt: clock.now.millisecondsSinceEpoch,
            ),
          );
      expect((await load())!.value, quotes);
      verifyCalls(1);
    });

    test('erro ao gravar não descarta a cotação', () async {
      await db.close();
      expect((await load())!.value, quotes);
      db = AppDatabase(NativeDatabase.memory());
    });

    test('histórico: cache por ativo e cancelamento', () async {
      final points = [PricePoint(DateTime.utc(2026), Decimal.one)];
      when(() => remote.history(CryptoAsset.bitcoin))
          .thenAnswer((_) async => Ok(points));
      await repository.history(CryptoAsset.bitcoin);
      await repository.history(CryptoAsset.bitcoin);
      verify(() => remote.history(CryptoAsset.bitcoin)).called(1);

      final cancel = CancelSignal();
      when(() => remote.history(CryptoAsset.solana, cancel: cancel))
          .thenAnswer((_) async => const Err(CancelledFailure()));
      expect(
        (await repository.history(
          CryptoAsset.solana,
          cancel: cancel,
        )).failureOrNull,
        const CancelledFailure(),
      );
    });

    test('posições vêm do ledger; ativo não suportado é ignorado', () async {
      await LedgerLocalDataSource(db).replace(
        ledger(
          [],
          positions: [
            PositionDto('solana', Decimal.parse('1.5')),
            PositionDto('bitcoin', Decimal.parse('0.00000001')),
            PositionDto('outro', Decimal.one),
          ],
        ),
        clock.now,
      );
      final positions = (await repository.watchPositions().first).fold(
        (v) => v,
        (f) => fail('$f'),
      );
      expect(positions.map((p) => p.asset), [
        CryptoAsset.bitcoin,
        CryptoAsset.solana,
      ]);
      expect(positions.first.quantity, Decimal.parse('0.00000001'));
    });

    test('posição corrompida vira CacheFailure', () async {
      await db
          .into(db.positions)
          .insert(
            const PositionsCompanion(
              assetId: Value('bitcoin'),
              quantity: Value('x'),
            ),
          );
      expect(
        (await repository.watchPositions().first).failureOrNull,
        const CacheFailure(),
      );
    });
  });

  group('preferências', () {
    test('persistem entre sessões', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferences.getInstance();
      final saved = const Preferences().copyWith(
        hideBalance: true,
        theme: AppThemeMode.dark,
        onboardingDone: true,
        biometricLock: true,
      );
      await SharedPreferencesRepository(store).save(saved);
      expect(SharedPreferencesRepository(store).load(), saved);
    });

    test('valores inválidos caem no padrão', () async {
      SharedPreferences.setMockInitialValues({
        'hide_balance': 'x',
        'theme': 'neon',
      });
      final store = await SharedPreferences.getInstance();
      expect(SharedPreferencesRepository(store).load(), const Preferences());
    });
  });
}
