import 'package:equatable/equatable.dart';

import 'calendar_date.dart';
import 'clock.dart';
import 'local_zone.dart';

/// Intervalo `[start, end)` em UTC.
class UtcRange extends Equatable {
  const UtcRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  @override
  List<Object?> get props => [start, end];
}

/// Dias inclusivos nas duas pontas.
class DateSpan extends Equatable {
  const DateSpan(this.first, this.last);

  final CalendarDate first;
  final CalendarDate last;

  int get days => last.differenceInDays(first) + 1;

  UtcRange toUtc(LocalZone zone) =>
      UtcRange(zone.startOfDayUtc(first), zone.startOfDayUtc(last.addDays(1)));

  @override
  List<Object?> get props => [first, last];
}

sealed class Period extends Equatable {
  const Period();

  /// `null` significa sem limite de data.
  DateSpan? resolve(CalendarDate today);

  /// Intervalo equivalente anterior, para comparação.
  DateSpan? previous(CalendarDate today) {
    final span = resolve(today);
    if (span == null) return null;
    return DateSpan(span.first.addDays(-span.days), span.first.addDays(-1));
  }

  @override
  List<Object?> get props => const [];
}

class AllTime extends Period {
  const AllTime();

  @override
  DateSpan? resolve(CalendarDate today) => null;
}

class LastDays extends Period {
  const LastDays(this.days) : assert(days > 0);

  final int days;

  @override
  DateSpan resolve(CalendarDate today) =>
      DateSpan(today.addDays(1 - days), today);

  @override
  List<Object?> get props => [days];
}

class CurrentMonth extends Period {
  const CurrentMonth();

  @override
  DateSpan resolve(CalendarDate today) =>
      DateSpan(CalendarDate(today.year, today.month, 1), today);

  /// Os mesmos dias do mês anterior, limitados ao tamanho dele.
  @override
  DateSpan previous(CalendarDate today) {
    final end = CalendarDate(today.year, today.month, 1).addDays(-1);
    return DateSpan(
      CalendarDate(end.year, end.month, 1),
      today.day < end.day ? CalendarDate(end.year, end.month, today.day) : end,
    );
  }
}

class CustomPeriod extends Period {
  const CustomPeriod(this.first, this.last);

  static const maxDays = 366;

  final CalendarDate first;
  final CalendarDate last;

  /// Inverte datas trocadas e limita a duração.
  @override
  DateSpan resolve(CalendarDate today) {
    final start = first.isAfter(last) ? last : first;
    var end = first.isAfter(last) ? first : last;
    final limit = start.addDays(maxDays - 1);
    if (end.isAfter(limit)) end = limit;
    return DateSpan(start, end);
  }

  @override
  List<Object?> get props => [first, last];
}

/// "Hoje" depende do relógio e do fuso; centralizado aqui.
class PeriodResolver {
  const PeriodResolver(this.clock, this.zone);

  final Clock clock;
  final LocalZone zone;

  CalendarDate get today => zone.dateOf(clock.nowUtc());

  DateSpan? span(Period period) => period.resolve(today);

  UtcRange? range(Period period) => span(period)?.toUtc(zone);
}
