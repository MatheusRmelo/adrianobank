import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/network/mock_scenario.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/transactions/data/ledger_dtos.dart';
import 'package:adrianobank/features/transactions/data/ledger_remote_datasource.dart';
import 'package:adrianobank/features/transactions/data/mock/ledger_mock_adapter.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fakes.dart';

void main() {
  Map<String, Object?> item([Map<String, Object?> changes = const {}]) => {
    'id': 'a',
    'description': 'Padaria',
    'amount_cents': 100,
    'direction': 'debit',
    'status': 'completed',
    'occurred_at': '2026-11-30T12:00:00Z',
    ...changes,
  };

  group('TransactionDto', () {
    test('aplica padrões aos campos opcionais', () {
      final parsed = TransactionDto.parse(item());
      expect(parsed.category, TransactionCategory.other);
      expect(parsed.method, 'outro');
      expect(parsed.trade, isNull);
    });

    test('converte o fuso para UTC', () {
      expect(
        TransactionDto.parse(item({'occurred_at': '2026-11-30T22:30:00-03:00'}))
            .occurredAt,
        DateTime.utc(2026, 12, 1, 1, 30),
      );
    });

    test('status novo vira unknown', () {
      expect(
        TransactionDto.parse(item({'status': 'em_analise'})).status,
        TransactionStatus.unknown,
      );
    });

    for (final (name, change) in <(String, Map<String, Object?>)>[
      ('valor decimal', {'amount_cents': 1.5}),
      ('valor texto', {'amount_cents': '100'}),
      ('valor negativo', {'amount_cents': -1}),
      ('valor nulo', {'amount_cents': null}),
      ('tipo desconhecido', {'direction': 'x'}),
      ('data sem fuso', {'occurred_at': '2026-11-30T12:00:00'}),
      ('data inválida', {'occurred_at': 'ontemZ'}),
      ('id vazio', {'id': ' '}),
      ('id com caminho', {'id': '../x'}),
      ('descrição enorme', {'description': 'x' * 201}),
      ('cripto sem quantidade', {'asset_id': 'bitcoin'}),
      (
        'cripto com quantidade zero',
        {'asset_id': 'bitcoin', 'quantity': '0', 'unit_price_cents': 1},
      ),
    ]) {
      test('rejeita $name', () {
        expect(() => TransactionDto.parse(item(change)), throwsFormatException);
      });
    }

    test('rejeita o que não é objeto', () {
      expect(() => TransactionDto.parse('x'), throwsFormatException);
    });
  });

  group('fetchAll', () {
    Future<Result<RemoteLedger>> fetch(
      Object? Function(Uri uri) transactions, {
      Object? positions = const {'data': <Object?>[]},
    }) => ApiLedgerDataSource(
      ClientHarness(
        (options) => json(switch (options.uri.path) {
          '/v1/account' => {'opening_balance_cents': 10},
          '/v1/positions' => positions,
          _ => transactions(options.uri),
        }),
      ).client,
    ).fetchAll();

    RemoteLedger ok(Result<RemoteLedger> result) =>
        result.fold((value) => value, (failure) => fail('$failure'));

    test('segue o cursor até o fim', () async {
      final result = ok(
        await fetch(
          (uri) => uri.queryParameters['cursor'] == null
              ? {
                  'data': [item()],
                  'next_cursor': 'p2',
                }
              : {
                  'data': [
                    item({'id': 'b'}),
                  ],
                  'next_cursor': null,
                },
        ),
      );
      expect(result.transactions.map((t) => t.id), ['a', 'b']);
      expect(result.inconsistentItems, 0);
    });

    test('item inválido, repetido ou desconhecido é contabilizado', () async {
      final result = ok(
        await fetch(
          (_) => {
            'data': [
              item(),
              item(),
              item({'id': 'b', 'amount_cents': -1}),
              item({'id': 'c', 'status': 'novo'}),
              null,
            ],
          },
          positions: {
            'data': [
              {'asset_id': 'bitcoin', 'quantity': 'x'},
              {'asset_id': 'solana', 'quantity': '1.5'},
            ],
          },
        ),
      );
      expect(result.transactions.map((t) => t.id), ['a', 'c']);
      expect(result.positions.single.assetId, 'solana');
      expect(result.inconsistentItems, 5);
    });

    test('cursor em laço não trava', () async {
      final result = await fetch(
        (_) => {'data': <Object?>[], 'next_cursor': 'x'},
      );
      expect(result.failureOrNull, const InvalidDataFailure());
    });

    test('envelope inválido é erro', () async {
      final result = await fetch((_) => {'data': 'x'});
      expect(result.failureOrNull, const InvalidDataFailure());
    });

    test('falha de rede interrompe', () async {
      final h = ClientHarness((_) => json({}, status: 401));
      expect(
        (await ApiLedgerDataSource(h.client).fetchAll()).failureOrNull,
        const UnauthorizedFailure(),
      );
    });
  });

  group('API simulada', () {
    late MockController controller;
    late FakeClock clock;

    Future<Result<RemoteLedger>> sync() {
      final adapter = LedgerMockAdapter(controller, clock);
      return ApiLedgerDataSource(
        ClientHarness((options) => adapter.fetch(options, null, null)).client,
      ).fetchAll();
    }

    setUp(() {
      controller = MockController();
      clock = FakeClock();
    });

    test('é determinística, válida e sem lançamento futuro', () async {
      final first = (await sync()).fold((v) => v, (f) => fail('$f'));
      final second = (await sync()).fold((v) => v, (f) => fail('$f'));
      expect(first.transactions, second.transactions);
      expect(first.transactions.length, greaterThan(300));
      expect(first.inconsistentItems, 0);
      expect(
        first.transactions.every((t) => !t.occurredAt.isAfter(clock.now)),
        isTrue,
      );
      expect(
        first.transactions.map((t) => t.status).toSet(),
        containsAll([
          TransactionStatus.completed,
          TransactionStatus.failed,
          TransactionStatus.refunded,
        ]),
      );
    });

    test('posição é a soma das compras concluídas', () async {
      final data = (await sync()).fold((v) => v, (f) => fail('$f'));
      for (final position in data.positions) {
        final bought = data.transactions
            .where(
              (t) =>
                  t.trade?.assetId == position.assetId &&
                  t.status == TransactionStatus.completed,
            )
            .map((t) => t.trade!.quantity)
            .reduce((a, b) => a + b);
        expect(position.quantity, bought);
      }
      expect(data.positions, hasLength(3));
    });

    test('o passado não muda com o tempo', () async {
      final before = (await sync()).fold((v) => v, (f) => fail('$f'));
      clock.now = clock.now.add(const Duration(days: 30));
      final after = (await sync()).fold((v) => v, (f) => fail('$f'));
      final byId = {for (final t in after.transactions) t.id: t};
      for (final t in before.transactions.where(
        (t) => t.status != TransactionStatus.pending,
      )) {
        if (DateTime.utc(2026, 11, 28).isAfter(t.occurredAt)) {
          expect(byId[t.id], t);
        }
      }
    });

    for (final (scenario, failure) in const [
      (MockScenario.offline, NetworkFailure()),
      (
        MockScenario.rateLimited,
        RateLimitFailure(retryAfter: Duration(seconds: 60)),
      ),
      (MockScenario.serverError, ServerFailure()),
      (MockScenario.malformed, InvalidDataFailure()),
    ]) {
      test('cenário ${scenario.name}', () async {
        controller.scenario = scenario;
        expect((await sync()).failureOrNull, failure);
      });
    }
  });
}
