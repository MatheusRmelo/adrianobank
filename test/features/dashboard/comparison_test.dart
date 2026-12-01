import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/dashboard/domain/get_dashboard.dart';
import 'package:adrianobank/features/transactions/domain/ledger_calculator.dart';
import 'package:adrianobank/features/transactions/domain/spending_comparison.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerFallbacks);

  group('percentual', () {
    for (final (current, previous, percent) in const [
      (88, 100, -12),
      (100, 100, 0),
      (150, 100, 50),
      (0, 100, -100),
      (1005, 1000, 1),
      (1004, 1000, 0),
      (995, 1000, -1),
      (100, 0, null),
      (0, 0, null),
      (9000000000000000000, 1000000000000000000, 800),
    ]) {
      test('$current contra $previous', () {
        expect(
          SpendingComparison(
            current: Money(current),
            previous: Money(previous),
          ).percent,
          percent,
        );
      });
    }
  });

  group('período anterior', () {
    const today = CalendarDate(2026, 11, 30);

    test('mesma duração, imediatamente antes', () {
      expect(
        const LastDays(7).previous(today),
        const DateSpan(CalendarDate(2026, 11, 17), CalendarDate(2026, 11, 23)),
      );
      expect(const AllTime().previous(today), isNull);
    });

    test('mês: mesmos dias do mês passado', () {
      expect(
        const CurrentMonth().previous(const CalendarDate(2026, 11, 10)),
        const DateSpan(CalendarDate(2026, 10, 1), CalendarDate(2026, 10, 10)),
      );
    });

    test('mês anterior mais curto e virada de ano', () {
      expect(
        const CurrentMonth().previous(const CalendarDate(2027, 3, 31)),
        const DateSpan(CalendarDate(2027, 2, 1), CalendarDate(2027, 2, 28)),
      );
      expect(
        const CurrentMonth().previous(const CalendarDate(2027, 1, 5)),
        const DateSpan(CalendarDate(2026, 12, 1), CalendarDate(2026, 12, 5)),
      );
    });
  });

  group('GetDashboard', () {
    // Agora: 30/11/2026 12:00 em UTC-3.
    Future<SpendingComparison?> compare(
      List<Transaction> items, {
      Period period = const LastDays(7),
      DateTime? oldest,
      FakeClock? clock,
    }) async {
      final repository = MockTransactions();
      when(() => repository.snapshot(any(), recent: any(named: 'recent')))
          .thenAnswer(
            (_) async => Ok(
              LedgerSnapshot(
                meta: testMeta,
                sums: const [],
                inRange: items,
                recent: const [],
                oldest: oldest,
              ),
            ),
          );
      final result = await GetDashboard(
        repository,
        const LedgerCalculator(FakeZone()),
        PeriodResolver(clock ?? FakeClock(), const FakeZone()),
      )(period);
      return result.fold((value) => value!.comparison, (f) => fail('$f'));
    }

    test('separa os dois períodos', () async {
      final result = await compare(
        [
          tx(cents: 88, at: DateTime.utc(2026, 11, 24, 3)),
          tx(cents: 100, at: DateTime.utc(2026, 11, 24, 2, 59)),
          tx(cents: 7, at: DateTime.utc(2026, 11, 17, 2, 59)),
        ],
        oldest: DateTime.utc(2026),
        clock: FakeClock(DateTime.utc(2026, 12, 1, 2, 59, 59)),
      );
      expect(
        result,
        const SpendingComparison(current: Money(88), previous: Money(100)),
      );
    });

    test('compara até a mesma hora do dia', () async {
      final result = await compare([
        tx(cents: 10, at: DateTime.utc(2026, 11, 23, 15)),
        tx(cents: 99, at: DateTime.utc(2026, 11, 23, 15, 0, 1)),
      ], oldest: DateTime.utc(2026));
      expect(result!.previous, const Money(10));
    });

    test('período encerrado usa o dia inteiro', () async {
      final result = await compare(
        [tx(cents: 99, at: DateTime.utc(2026, 11, 10, 2, 59))],
        period: const CustomPeriod(
          CalendarDate(2026, 11, 10),
          CalendarDate(2026, 11, 10),
        ),
        oldest: DateTime.utc(2026),
      );
      expect(result!.previous, const Money(99));
    });

    test('mês anterior mais curto conta o último dia inteiro', () async {
      final result = await compare(
        [tx(cents: 99, at: DateTime.utc(2027, 3, 1, 2, 59))],
        period: const CurrentMonth(),
        oldest: DateTime.utc(2026),
        clock: FakeClock(DateTime.utc(2027, 3, 31, 15)),
      );
      expect(result!.previous, const Money(99));
    });

    test('sem histórico completo não compara', () async {
      expect(await compare([]), isNull);
      expect(
        await compare([], oldest: DateTime.utc(2026, 11, 17, 3, 0, 1)),
        isNull,
      );
      expect(
        await compare([], oldest: DateTime.utc(2026, 11, 17, 3)),
        isNotNull,
      );
    });
  });
}
