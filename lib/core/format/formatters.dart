import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import '../money/money.dart';
import '../time/calendar_date.dart';
import '../time/local_zone.dart';

/// Formatação pt-BR. Dinheiro é montado a partir dos centavos inteiros.
class Formatters {
  const Formatters(this._zone);

  static const _locale = 'pt_BR';

  final LocalZone _zone;

  String money(Money value) {
    // BigInt: o módulo do menor inteiro não cabe em 64 bits.
    final cents = BigInt.from(value.cents).abs();
    final hundred = BigInt.from(100);
    final whole = _group((cents ~/ hundred).toString());
    final fraction = (cents % hundred).toString().padLeft(2, '0');
    return '${value.isNegative ? '-' : ''}R\$ $whole,$fraction';
  }

  String signedMoney(Money value, {required bool isCredit}) =>
      '${isCredit ? '+' : '-'} ${money(value)}';

  String quantity(Decimal value) => value.toString().replaceAll('.', ',');

  String percent(Decimal value) {
    final text = value.abs().toStringAsFixed(2).replaceAll('.', ',');
    return '${value < Decimal.zero ? '-' : '+'}$text%';
  }

  String date(CalendarDate date) =>
      DateFormat('dd/MM/yyyy', _locale).format(_wall(date));

  String shortDate(CalendarDate date) =>
      DateFormat('dd/MM', _locale).format(_wall(date));

  String shortDay(CalendarDate date, CalendarDate today) =>
      switch (today.differenceInDays(date)) {
        0 => 'Hoje',
        1 => 'Ontem',
        _ => shortDate(date),
      };

  String monthYear(CalendarDate date) =>
      capitalize(DateFormat("MMMM 'de' yyyy", _locale).format(_wall(date)));

  static String capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  String dayHeader(CalendarDate date, CalendarDate today) => switch (today
      .differenceInDays(date)) {
    0 => 'Hoje',
    1 => 'Ontem',
    _ => capitalize(
      DateFormat(
        date.year == today.year ? "EEEE, d 'de' MMMM" : "d 'de' MMMM 'de' yyyy",
        _locale,
      ).format(_wall(date)),
    ),
  };

  String time(DateTime utc) =>
      DateFormat('HH:mm', _locale).format(_zone.toLocal(utc));

  String dateTime(DateTime utc) =>
      DateFormat("dd/MM/yyyy 'às' HH:mm", _locale).format(_zone.toLocal(utc));

  DateTime _wall(CalendarDate date) =>
      DateTime.utc(date.year, date.month, date.day);

  static String _group(String digits) =>
      digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
}
