import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/ledger_calculator.dart';
import 'package:adrianobank/features/transactions/domain/period_summary.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  const calculator = LedgerCalculator(FakeZone());
  const day = CalendarDate(2026, 11, 30);
  const oneDay = DateSpan(day, day);

  group('saldo', () {
    // (tipo, status) -> efeito no disponível e no reservado.
    final rules = {
      for (final type in TransactionType.values)
        for (final status in TransactionStatus.values)
          (type, status): switch ((type, status)) {
            (TransactionType.credit, TransactionStatus.completed) => (100, 0),
            (TransactionType.debit, TransactionStatus.completed) => (-100, 0),
            (TransactionType.debit, TransactionStatus.pending) => (-100, 100),
            _ => (0, 0),
          },
    };
    rules.forEach((key, effect) {
      test('${key.$1.name}/${key.$2.name}', () {
        final balance = calculator.balance(const Money(1000), [
          LedgerSum(key.$1, key.$2, const Money(100)),
        ]);
        expect(balance.available.cents, 1000 + effect.$1);
        expect(balance.reserved.cents, effect.$2);
      });
    });

    test('sem transações é o saldo inicial', () {
      expect(
        calculator.balance(Money.zero, const []),
        const Balance(available: Money.zero, reserved: Money.zero),
      );
    });

    test('pode ficar negativo', () {
      final balance = calculator.balance(Money.zero, const [
        LedgerSum(TransactionType.debit, TransactionStatus.completed, Money(1)),
      ]);
      expect(balance.available, const Money(-1));
    });

    test('soma trilhões de reais sem perder centavos', () {
      const sum = LedgerSum(
        TransactionType.credit,
        TransactionStatus.completed,
        Money(900000000000001),
      );
      expect(
        calculator.balance(Money.zero, const [sum, sum, sum]).available.cents,
        2700000000000003,
      );
    });
  });

  group('resumo', () {
    test('lista vazia produz zeros e mantém os intervalos', () {
      final summary = calculator.summarize(
        const DateSpan(CalendarDate(2026, 11, 24), day),
        const [],
      );
      expect(summary.buckets, hasLength(7));
      expect(summary.income, Money.zero);
      expect(summary.expense, Money.zero);
    });

    test('só concluídas entram nos totais', () {
      final summary = calculator.summarize(oneDay, [
        for (final status in TransactionStatus.values)
          tx(status: status, cents: 100),
        tx(type: TransactionType.credit, cents: 250),
        tx(cents: 0),
      ]);
      expect(summary.expense, const Money(100));
      expect(summary.income, const Money(250));
    });

    test('23:59 e 00:00 locais caem em dias diferentes', () {
      final summary = calculator.summarize(
        const DateSpan(CalendarDate(2026, 11, 29), day),
        [
          tx(cents: 1, at: DateTime.utc(2026, 11, 30, 2, 59, 59)),
          tx(cents: 2, at: DateTime.utc(2026, 11, 30, 3)),
        ],
      );
      expect(summary.buckets.map((b) => b.expense.cents), [1, 2]);
    });

    test('ignora transações fora do período', () {
      final summary = calculator.summarize(oneDay, [
        tx(at: DateTime.utc(2026, 11, 30, 2, 59)),
        tx(at: DateTime.utc(2026, 12, 1, 3)),
      ]);
      expect(summary.expense, Money.zero);
    });

    test('acima de 31 dias agrupa por semana e o último é parcial', () {
      final span = const LastDays(32).resolve(day);
      final buckets = calculator.summarize(span, const []).buckets;
      expect(buckets, hasLength(5));
      expect(buckets.first.last.differenceInDays(buckets.first.first), 6);
      expect(buckets.last.last, day);
      expect(
        calculator.summarize(const LastDays(31).resolve(day), const []).buckets,
        hasLength(31),
      );
    });

    test('categorias somam o total de saídas, da maior para a menor', () {
      Transaction of(
        TransactionCategory category,
        int cents, {
        TransactionType type = TransactionType.debit,
        TransactionStatus status = TransactionStatus.completed,
      }) => Transaction(
        id: 'x',
        description: 'x',
        amount: Money(cents),
        type: type,
        status: status,
        occurredAt: DateTime.utc(2026, 11, 30, 12),
        category: category,
        method: 'pix',
      );
      final summary = calculator.summarize(oneDay, [
        of(TransactionCategory.food, 10),
        of(TransactionCategory.home, 50),
        of(TransactionCategory.food, 20),
        of(TransactionCategory.health, 0),
        of(TransactionCategory.leisure, 99, status: TransactionStatus.pending),
        of(TransactionCategory.salary, 99, type: TransactionType.credit),
      ]);
      expect(summary.byCategory, const [
        CategoryTotal(TransactionCategory.home, Money(50)),
        CategoryTotal(TransactionCategory.food, Money(30)),
      ]);
      expect(summary.expense, const Money(80));
    });

    test('100 mil transações somam exatamente', () {
      final summary = calculator.summarize(
        oneDay,
        Iterable.generate(100000, (_) => tx(cents: 10)),
      );
      expect(summary.expense, const Money(1000000));
    });
  });

  group('TransactionFilter', () {
    test('sanitiza a busca', () {
      expect(TransactionFilter.sanitizeQuery('  a\n\t b \x00 '), 'a b');
      expect(
        const TransactionFilter().copyWith(query: 'x' * 200).query.length,
        TransactionFilter.maxQueryLength,
      );
    });

    test('indica se há filtro ativo', () {
      expect(const TransactionFilter().isActive, isFalse);
      expect(const TransactionFilter(query: 'a').isActive, isTrue);
      expect(const TransactionFilter(period: CurrentMonth()).isActive, isTrue);
    });
  });
}
