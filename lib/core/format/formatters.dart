import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import '../money/money.dart';
import '../time/calendar_date.dart';
import '../time/local_zone.dart';

/// Formatação no idioma do app (pt-BR por padrão; inglês). A conta é em real:
/// muda só a pontuação e as datas. Dinheiro é montado a partir dos centavos.
class Formatters {
  const Formatters(this._zone, {String language = 'pt'})
    : _english = language == 'en';

  final LocalZone _zone;
  final bool _english;

  String get _locale => _english ? 'en_US' : 'pt_BR';

  String get _thousands => _english ? ',' : '.';

  String get _decimal => _english ? '.' : ',';

  /// Mesma zona, outro idioma.
  Formatters forLanguage(String language) =>
      Formatters(_zone, language: language);

  String money(Money value) {
    // BigInt: o módulo do menor inteiro não cabe em 64 bits.
    final cents = BigInt.from(value.cents).abs();
    final hundred = BigInt.from(100);
    final whole = _group((cents ~/ hundred).toString());
    final fraction = (cents % hundred).toString().padLeft(2, '0');
    return '${value.isNegative ? '-' : ''}R\$ $whole$_decimal$fraction';
  }

  String signedMoney(Money value, {required bool isCredit}) =>
      '${isCredit ? '+' : '-'} ${money(value)}';

  String quantity(Decimal value) => value.toString().replaceAll('.', _decimal);

  String percent(Decimal value) {
    final text = value.abs().toStringAsFixed(2).replaceAll('.', _decimal);
    return '${value < Decimal.zero ? '-' : '+'}$text%';
  }

  String date(CalendarDate date) => DateFormat(
    _english ? 'MM/dd/yyyy' : 'dd/MM/yyyy',
    _locale,
  ).format(_wall(date));

  String shortDate(CalendarDate date) =>
      DateFormat(_english ? 'MM/dd' : 'dd/MM', _locale).format(_wall(date));

  String get _today => _english ? 'Today' : 'Hoje';

  String get _yesterday => _english ? 'Yesterday' : 'Ontem';

  String shortDay(CalendarDate date, CalendarDate today) =>
      switch (today.differenceInDays(date)) {
        0 => _today,
        1 => _yesterday,
        _ => shortDate(date),
      };

  String monthYear(CalendarDate date) => capitalize(
    DateFormat(
      _english ? 'MMMM yyyy' : "MMMM 'de' yyyy",
      _locale,
    ).format(_wall(date)),
  );

  static String capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  String dayHeader(CalendarDate date, CalendarDate today) {
    final sameYear = date.year == today.year;
    return switch (today.differenceInDays(date)) {
      0 => _today,
      1 => _yesterday,
      _ => capitalize(
        DateFormat(switch ((_english, sameYear)) {
          (true, true) => 'EEEE, MMMM d',
          (true, false) => 'MMMM d, yyyy',
          (false, true) => "EEEE, d 'de' MMMM",
          (false, false) => "d 'de' MMMM 'de' yyyy",
        }, _locale).format(_wall(date)),
      ),
    };
  }

  String time(DateTime utc) => DateFormat(
    _english ? 'h:mm a' : 'HH:mm',
    _locale,
  ).format(_zone.toLocal(utc));

  String dateTime(DateTime utc) => DateFormat(
    _english ? "MM/dd/yyyy 'at' h:mm a" : "dd/MM/yyyy 'às' HH:mm",
    _locale,
  ).format(_zone.toLocal(utc));

  DateTime _wall(CalendarDate date) =>
      DateTime.utc(date.year, date.month, date.day);

  String _group(String digits) =>
      digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => _thousands);
}
