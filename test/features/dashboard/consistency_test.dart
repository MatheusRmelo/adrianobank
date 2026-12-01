import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/network/mock_scenario.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/dashboard/domain/get_dashboard.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:adrianobank/features/transactions/data/ledger_remote_datasource.dart';
import 'package:adrianobank/features/transactions/data/mock/ledger_generator.dart';
import 'package:adrianobank/features/transactions/data/mock/ledger_mock_adapter.dart';
import 'package:adrianobank/features/transactions/data/transaction_repository_impl.dart';
import 'package:adrianobank/features/transactions/domain/ledger_calculator.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fakes.dart';

/// Pilha real (HTTP simulado → banco → domínio), sem mocks entre camadas.
void main() {
  late AppDatabase db;
  late TransactionRepository repository;
  late GetDashboard getDashboard;
  late PeriodResolver periods;

  setUp(() async {
    final clock = FakeClock();
    final adapter = LedgerMockAdapter(MockController(), clock);
    db = AppDatabase(NativeDatabase.memory());
    repository = TransactionRepositoryImpl(
      ApiLedgerDataSource(
        ClientHarness((options) => adapter.fetch(options, null, null)).client,
      ),
      LedgerLocalDataSource(db),
      clock,
    );
    periods = PeriodResolver(clock, const FakeZone());
    getDashboard = GetDashboard(
      repository,
      const LedgerCalculator(FakeZone()),
      periods,
    );
  });
  tearDown(() => db.close());

  Future<List<Transaction>> statement(Period period) async {
    final all = <Transaction>[];
    PageCursor? cursor;
    do {
      final page = (await repository.page(
        filter: TransactionFilter(period: period),
        range: periods.range(period),
        limit: 30,
        after: cursor,
      )).fold((v) => v, (f) => fail('$f'));
      all.addAll(page.items);
      cursor = page.next;
    } while (cursor != null);
    return all;
  }

  Money total(
    Iterable<Transaction> items,
    TransactionType type,
    TransactionStatus status,
  ) => items
      .where((t) => t.type == type && t.status == status)
      .fold(Money.zero, (sum, t) => sum + t.amount);

  test('sem sincronizar não há dashboard', () async {
    final result = await getDashboard(const LastDays(7));
    expect(result.fold((v) => v, (f) => fail('$f')), isNull);
  });

  test('saldo do dashboard = saldo recalculado pelo extrato', () async {
    await repository.sync();
    final dashboard = (await getDashboard(const LastDays(7)))
        .fold((v) => v!, (f) => fail('$f'));
    final all = await statement(const AllTime());
    final expected =
        const Money(LedgerGenerator.openingBalanceCents) +
        total(all, TransactionType.credit, TransactionStatus.completed) -
        total(all, TransactionType.debit, TransactionStatus.completed) -
        total(all, TransactionType.debit, TransactionStatus.pending);

    expect(dashboard.balance.available, expected);
    expect(
      dashboard.balance.reserved,
      total(all, TransactionType.debit, TransactionStatus.pending),
    );
    expect(dashboard.recent, all.take(5));
    expect(dashboard.balance.available.isNegative, isFalse);
  });

  for (final period in const <Period>[
    LastDays(7),
    LastDays(30),
    LastDays(90),
    CurrentMonth(),
  ]) {
    test('totais de $period = soma do extrato filtrado', () async {
      await repository.sync();
      final summary = (await getDashboard(period))
          .fold((v) => v!, (f) => fail('$f'))
          .summary;
      final items = await statement(period);
      const done = TransactionStatus.completed;
      expect(summary.income, total(items, TransactionType.credit, done));
      expect(summary.expense, total(items, TransactionType.debit, done));
    });
  }

  test('detalhe é igual ao item do extrato', () async {
    await repository.sync();
    for (final item in (await statement(const LastDays(7)))) {
      final detail = await repository.watchById(item.id).first;
      expect(detail.fold((v) => v, (_) => null), item);
    }
  });
}
