import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/budgets/data/secure_budget_repository.dart';
import 'package:adrianobank/features/budgets/domain/budget.dart';
import 'package:adrianobank/features/budgets/domain/get_budgets.dart';
import 'package:adrianobank/features/budgets/presentation/budget_cubit.dart';
import 'package:adrianobank/features/budgets/presentation/money_input.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:adrianobank/core/format/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';

void main() {
  const food = TransactionCategory.food;
  const home = TransactionCategory.home;

  BudgetStatus status(int spent, int limit) =>
      BudgetStatus(category: food, limit: Money(limit), spent: Money(spent));

  group('nível', () {
    for (final (spent, limit, level, percent) in const [
      (0, 100, BudgetLevel.ok, 0),
      (79, 100, BudgetLevel.ok, 79),
      (7999, 10000, BudgetLevel.ok, 79),
      (80, 100, BudgetLevel.near, 80),
      (9999, 10000, BudgetLevel.near, 99),
      (100, 100, BudgetLevel.reached, 100),
      (101, 100, BudgetLevel.exceeded, 101),
      (10001, 10000, BudgetLevel.exceeded, 100),
      (9000000000000000000, 100000000, BudgetLevel.exceeded, 9000000000000),
    ]) {
      test('$spent de $limit', () {
        expect(status(spent, limit).level, level);
        expect(status(spent, limit).percent, percent);
      });
    }
  });

  group('regras', () {
    test('conta saídas concluídas e pendentes, e ordena por uso', () {
      final result = BudgetRules.evaluate(
        const {home: Money(1000), food: Money(1000)},
        [
          for (final status in TransactionStatus.values)
            tx(status: status, cents: 100),
          tx(type: TransactionType.credit, cents: 999),
        ],
      );
      expect(result, const [
        BudgetStatus(category: food, limit: Money(1000), spent: Money(200)),
        BudgetStatus(category: home, limit: Money(1000), spent: Money.zero),
      ]);
    });

    test('limites válidos', () {
      for (final (cents, valid) in const [
        (-1, false),
        (0, false),
        (1, true),
        (100000000, true),
        (100000001, false),
      ]) {
        expect(BudgetRules.isValid(Money(cents)), valid, reason: '$cents');
      }
      expect(
        BudgetRules.categories,
        isNot(contains(TransactionCategory.salary)),
      );
    });
  });

  group('armazenamento', () {
    Future<Map<TransactionCategory, Money>> load(String? raw) async =>
        (await SecureBudgetRepository(
          MemorySecureStore({'category_limits': ?raw}),
        ).load()).fold((value) => value, (f) => fail('$f'));

    test('ida e volta', () async {
      final store = MemorySecureStore();
      await SecureBudgetRepository(store).save(const {food: Money(5)});
      expect(
        (await SecureBudgetRepository(
          store,
        ).load()).fold((v) => v, (_) => null),
        const {food: Money(5)},
      );
    });

    test('ausente, corrompido ou inválido não quebra', () async {
      for (final raw in [
        null,
        '',
        '{',
        '[]',
        '"x"',
        '{"food":"1"}',
        '{"food":-1}',
        '{"novo":1}',
        '{"food":1.5}',
      ]) {
        expect(await load(raw), isEmpty, reason: raw);
      }
      expect(await load('{"food":0,"home":7}'), const {home: Money(7)});
    });

    test('falha do cofre vira CacheFailure', () async {
      final repository = SecureBudgetRepository(
        MemorySecureStore()..broken = true,
      );
      expect((await repository.load()).failureOrNull, const CacheFailure());
      expect(
        (await repository.save(const {})).failureOrNull,
        const CacheFailure(),
      );
    });
  });

  group('BudgetCubit', () {
    late MockTransactions transactions;
    late MemorySecureStore store;
    late StreamController<Result<LedgerMeta?>> metas;
    late List<Transaction> month;

    setUpAll(registerFallbacks);
    setUp(() {
      transactions = MockTransactions();
      store = MemorySecureStore();
      metas = StreamController();
      month = [tx(cents: 900)];
      when(transactions.watchMeta).thenAnswer((_) => metas.stream);
      when(() => transactions.snapshot(any(), recent: any(named: 'recent')))
          .thenAnswer(
            (_) async => Ok(
              LedgerSnapshot(
                meta: testMeta,
                sums: const [],
                inRange: month,
                recent: const [],
              ),
            ),
          );
    });

    BudgetCubit build() {
      final repository = SecureBudgetRepository(store);
      final cubit = BudgetCubit(
        GetBudgets(
          repository,
          transactions,
          PeriodResolver(FakeClock(), const FakeZone()),
        ),
        repository,
        transactions,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('cria, altera e remove', () async {
      final cubit = build();
      expect(await cubit.setLimit(food, const Money(1000)), isNull);
      expect(cubit.state.alerts.single.level, BudgetLevel.near);
      await cubit.setLimit(food, const Money(5000));
      expect(cubit.state.alerts, isEmpty);
      expect(cubit.state.of(food)!.remaining, const Money(4100));
      await cubit.setLimit(food, null);
      expect(cubit.state.items, isEmpty);
    });

    test('consulta só o mês corrente', () async {
      await build().refresh();
      final range = verify(() => transactions.snapshot(captureAny(), recent: 0))
          .captured
          .single;
      expect(
        range,
        UtcRange(DateTime.utc(2026, 11, 1, 3), DateTime.utc(2026, 12, 1, 3)),
      );
    });

    test('rejeita valor e categoria inválidos', () async {
      final cubit = build();
      expect(
        await cubit.setLimit(food, Money.zero),
        const InvalidDataFailure(),
      );
      expect(
        await cubit.setLimit(TransactionCategory.salary, const Money(1)),
        const InvalidDataFailure(),
      );
      expect(store.values, isEmpty);
    });

    test('falha ao ler não apaga os limites existentes', () async {
      final cubit = build();
      await cubit.setLimit(food, const Money(1000));
      final saved = store.values;
      store.broken = true;
      expect(await cubit.setLimit(home, const Money(1)), const CacheFailure());
      store.broken = false;
      expect(store.values, saved);
    });

    test('nova sincronização atualiza o aviso', () async {
      final cubit = build();
      await cubit.setLimit(food, const Money(1000));
      month = [tx(cents: 1500)];
      metas.add(Ok(testMeta));
      await pumpEventQueue();
      expect(cubit.state.alerts.single.level, BudgetLevel.exceeded);
    });

    test('falha ao atualizar preserva a lista', () async {
      final cubit = build();
      await cubit.setLimit(food, const Money(1000));
      when(() => transactions.snapshot(any(), recent: any(named: 'recent')))
          .thenAnswer((_) async => const Err(CacheFailure()));
      await cubit.refresh();
      expect(cubit.state.failure, const CacheFailure());
      expect(cubit.state.items, hasLength(1));
    });
  });

  group('entrada de valor', () {
    const input = MoneyInputFormatter(Formatters(FakeZone()));
    String type(String text) => input
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
        .text;

    test('dígitos entram pelos centavos', () {
      expect(type('5'), 'R\$ 0,05');
      expect(type('R\$ 0,051'), 'R\$ 0,51');
      expect(type('123456'), 'R\$ 1.234,56');
      expect(type('abc'), 'R\$ 0,00');
      expect(MoneyInputFormatter.parse('R\$ 1.234,56'), const Money(123456));
      expect(MoneyInputFormatter.parse(''), Money.zero);
    });

    test('limita o tamanho', () {
      const old = TextEditingValue(text: 'R\$ 1,00');
      expect(
        input.formatEditUpdate(old, TextEditingValue(text: '9' * 12)),
        old,
      );
    });
  });
}
