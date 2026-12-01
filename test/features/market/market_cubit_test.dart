import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/cancel_signal.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/presentation/market_cubit.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/preferences/presentation/preferences_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class _BrokenPreferences extends MemoryPreferences {
  @override
  Future<void> save(Preferences preferences) async => throw Exception('disco');
}

void main() {
  late MockMarket repository;
  final quotes = Cached([
    Quote(
      asset: CryptoAsset.bitcoin,
      price: Decimal.fromInt(100),
      updatedAt: DateTime.utc(2026),
    ),
  ], fetchedAt: DateTime.utc(2026));

  setUpAll(registerFallbacks);
  setUp(() {
    repository = MockMarket();
    when(repository.watchPositions).thenAnswer(
      (_) => Stream.value(
        Ok([Position(CryptoAsset.bitcoin, Decimal.parse('0.5'))]),
      ),
    );
  });

  blocTest<MarketCubit, MarketState>(
    'combina posição e cotação',
    setUp: () =>
        when(() => repository.quotes(force: false))
            .thenAnswer((_) async => Ok(quotes)),
    build: () => MarketCubit(repository),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.portfolio!.total, const Money(5000));
      expect(cubit.state.isLoading, isFalse);
    },
  );

  blocTest<MarketCubit, MarketState>(
    'falha não esconde as posições nem a última cotação',
    setUp: () =>
        when(() => repository.quotes(force: true))
            .thenAnswer((_) async => const Err(RateLimitFailure())),
    build: () => MarketCubit(repository),
    seed: () => MarketState(quotes: quotes),
    act: (cubit) => cubit.load(force: true),
    verify: (cubit) {
      expect(cubit.state.failure, const RateLimitFailure());
      expect(cubit.state.portfolio!.total, const Money(5000));
    },
  );

  blocTest<MarketCubit, MarketState>(
    'falha ao ler posições',
    setUp: () =>
        when(repository.watchPositions)
            .thenAnswer((_) => Stream.value(const Err(CacheFailure()))),
    build: () => MarketCubit(repository),
    wait: Duration.zero,
    verify: (cubit) {
      expect(cubit.state.failure, const CacheFailure());
      expect(cubit.state.portfolio, isNull);
    },
  );

  test('histórico: sucesso e erro', () async {
    final history = Cached([
      PricePoint(DateTime.utc(2026), Decimal.one),
    ], fetchedAt: DateTime.utc(2026));
    final answers = <Result<Cached<List<PricePoint>>>>[
      const Err(NetworkFailure()),
      Ok(history),
    ];
    when(() => repository.history(any(), cancel: any(named: 'cancel')))
        .thenAnswer((_) async => answers.removeAt(0));
    final cubit = AssetHistoryCubit(repository, CryptoAsset.bitcoin);
    await cubit.load();
    expect(cubit.state.failure, const NetworkFailure());
    await cubit.load();
    expect(cubit.state, AssetHistoryState(history: history));
    await cubit.close();
  });

  test('fechar a tela cancela a requisição', () async {
    CancelSignal? signal;
    final gate = Completer<Result<Cached<List<PricePoint>>>>();
    when(() => repository.history(any(), cancel: any(named: 'cancel')))
        .thenAnswer((call) {
          signal = call.namedArguments[#cancel] as CancelSignal?;
          return gate.future;
        });
    final cubit = AssetHistoryCubit(repository, CryptoAsset.bitcoin);
    final pending = cubit.load();
    await cubit.close();
    expect(signal!.isCancelled, isTrue);
    gate.complete(const Err(CancelledFailure()));
    await pending;
  });

  group('PreferencesCubit', () {
    test('persiste saldo oculto e tema', () async {
      final store = MemoryPreferences();
      final cubit = PreferencesCubit(store, FakeAuthenticator())
        ..setTheme(AppThemeMode.dark)
        ..completeOnboarding();
      await cubit.toggleBalance();
      expect(store.saved, cubit.state);
      expect(
        PreferencesCubit(store, FakeAuthenticator()).state.hideBalance,
        isTrue,
      );
      expect(
        PreferencesCubit(store, FakeAuthenticator()).state.onboardingDone,
        isTrue,
      );
      await cubit.setHideBalance(hide: false);
      expect(store.saved.hideBalance, isFalse);
      await cubit.close();
    });

    test('falha ao gravar mantém a escolha', () async {
      final cubit = PreferencesCubit(_BrokenPreferences(), FakeAuthenticator());
      await cubit.toggleBalance();
      await pumpEventQueue();
      expect(cubit.state.hideBalance, isTrue);
      await cubit.close();
    });
  });
}
