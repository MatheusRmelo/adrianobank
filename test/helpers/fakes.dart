import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/time/clock.dart';
import 'package:adrianobank/core/time/local_zone.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';

class FakeClock implements Clock {
  FakeClock([DateTime? now]) : now = now ?? DateTime.utc(2026, 11, 30, 15);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

/// Fuso com deslocamento por dia, para simular horário de verão.
class FakeZone implements LocalZone {
  const FakeZone({this.hours = -3, this.dstStart, this.dstEnd});

  final int hours;

  /// Primeiro e último (exclusivo) instantes UTC com uma hora a mais.
  final DateTime? dstStart;
  final DateTime? dstEnd;

  Duration _offset(DateTime utc) {
    final start = dstStart;
    final end = dstEnd;
    final dst =
        start != null &&
        end != null &&
        !utc.isBefore(start) &&
        utc.isBefore(end);
    return Duration(hours: hours + (dst ? 1 : 0));
  }

  @override
  DateTime toLocal(DateTime utc) => utc.add(_offset(utc));

  @override
  CalendarDate dateOf(DateTime utc) {
    final local = toLocal(utc);
    return CalendarDate(local.year, local.month, local.day);
  }

  @override
  DateTime startOfDayUtc(CalendarDate date) {
    final wall = DateTime.utc(date.year, date.month, date.day);
    final early = wall.subtract(Duration(hours: hours + 1));
    return dateOf(early) == date && _offset(early).inHours == hours + 1
        ? early
        : wall.subtract(Duration(hours: hours));
  }
}

Transaction tx({
  String id = 'tx-1',
  String description = 'Padaria',
  int cents = 1000,
  TransactionType type = TransactionType.debit,
  TransactionStatus status = TransactionStatus.completed,
  DateTime? at,
}) => Transaction(
  id: id,
  description: description,
  amount: Money(cents),
  type: type,
  status: status,
  occurredAt: at ?? DateTime.utc(2026, 11, 30, 12),
  category: TransactionCategory.food,
  method: 'pix',
);
