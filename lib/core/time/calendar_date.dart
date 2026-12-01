import 'package:equatable/equatable.dart';

/// Dia do calendário, sem hora nem fuso.
class CalendarDate extends Equatable implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  // UTC não tem horário de verão, então a aritmética de dias é exata.
  DateTime get _utc => DateTime.utc(year, month, day);

  CalendarDate addDays(int days) {
    final date = DateTime.utc(year, month, day + days);
    return CalendarDate(date.year, date.month, date.day);
  }

  int differenceInDays(CalendarDate other) =>
      _utc.difference(other._utc).inDays;

  bool isBefore(CalendarDate other) => compareTo(other) < 0;

  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDate other) => _utc.compareTo(other._utc);

  @override
  List<Object?> get props => [year, month, day];
}
