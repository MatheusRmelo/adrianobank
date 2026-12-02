import 'dart:convert';
import 'dart:io';

import 'package:adrianobank/core/format/formatters.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/l10n/l10n.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../helpers/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('português e inglês têm as mesmas chaves', () {
    Set<String> keys(String lang) =>
        (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
                as Map<String, Object?>)
            .keys
            .where((key) => !key.startsWith('@'))
            .toSet();
    expect(keys('en'), keys('pt'));
  });

  test('idioma do aparelho: inglês se for inglês, senão português', () {
    const supported = [Locale('pt', 'BR'), Locale('en')];
    expect(
      resolveLocale(const Locale('en', 'GB'), supported).languageCode,
      'en',
    );
    expect(resolveLocale(const Locale('es'), supported), defaultLocale);
    expect(resolveLocale(null, supported), defaultLocale);
    expect(l10nFor(const Locale('fr')).tabHome, 'Início');
    expect(l10nFor(const Locale('en', 'US')).tabHome, 'Home');
  });

  group('Formatters em inglês', () {
    const en = Formatters(FakeZone(), language: 'en');
    const pt = Formatters(FakeZone());
    const today = CalendarDate(2026, 12, 2);

    test('dinheiro, quantidade e percentual', () {
      expect(en.money(const Money(-123456789)), '-R\$ 1,234,567.89');
      expect(pt.money(const Money(-123456789)), '-R\$ 1.234.567,89');
      expect(en.quantity(Decimal.parse('0.125')), '0.125');
      expect(pt.quantity(Decimal.parse('0.125')), '0,125');
      expect(en.percent(Decimal.parse('-1.5')), '-1.50%');
    });

    test('datas', () {
      const date = CalendarDate(2026, 11, 28);
      expect(en.date(date), '11/28/2026');
      expect(pt.date(date), '28/11/2026');
      expect(en.dayHeader(date, today), 'Saturday, November 28');
      expect(pt.dayHeader(date, today), 'Sábado, 28 de novembro');
      expect(en.dayHeader(today, today), 'Today');
      expect(en.monthYear(date), 'November 2026');
    });
  });
}
