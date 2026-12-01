import 'calendar_date.dart';

/// Conversão entre UTC e o fuso de exibição.
abstract interface class LocalZone {
  CalendarDate dateOf(DateTime utc);

  DateTime startOfDayUtc(CalendarDate date);

  /// Data e hora de parede, apenas para formatação.
  DateTime toLocal(DateTime utc);
}

class DeviceZone implements LocalZone {
  const DeviceZone();

  @override
  CalendarDate dateOf(DateTime utc) {
    final local = utc.toLocal();
    return CalendarDate(local.year, local.month, local.day);
  }

  @override
  DateTime startOfDayUtc(CalendarDate date) =>
      DateTime(date.year, date.month, date.day).toUtc();

  @override
  DateTime toLocal(DateTime utc) => utc.toLocal();
}
