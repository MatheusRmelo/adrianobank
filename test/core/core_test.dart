import 'package:adrianobank/core/config/env.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/time/local_zone.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('Money', () {
    for (final (input, cents) in [
      ('0', 0),
      ('0.004', 0),
      ('0.005', 1),
      ('0.995', 100),
      ('1.005', 101),
      ('2.675', 268),
      ('-0.005', -1),
      ('-0.004', 0),
      ('90000000000000.01', 9000000000000001),
    ]) {
      test('arredonda $input para $cents centavos', () {
        expect(Money.fromDecimal(Decimal.parse(input)).cents, cents);
      });
    }

    test('0,10 + 0,20 é exatamente 0,30', () {
      expect(const Money(10) + const Money(20), const Money(30));
    });

    test('subtrai, nega e compara', () {
      expect(const Money(5) - const Money(8), const Money(-3));
      expect(-const Money(5), const Money(-5));
      expect(const Money(-1).isNegative, isTrue);
      expect(Money.zero.isZero, isTrue);
      expect(const Money(1).compareTo(const Money(2)), isNegative);
    });

    test('rejeita valor que não cabe em 64 bits', () {
      expect(
        () => Money.fromDecimal(Decimal.parse('999999999999999999999')),
        throwsRangeError,
      );
    });
  });

  group('CalendarDate', () {
    test('trata ano bissexto e virada de ano', () {
      expect(
        const CalendarDate(2028, 2, 28).addDays(1),
        const CalendarDate(2028, 2, 29),
      );
      expect(
        const CalendarDate(2026, 2, 28).addDays(1),
        const CalendarDate(2026, 3, 1),
      );
      expect(
        const CalendarDate(2026, 12, 31).addDays(1),
        const CalendarDate(2027, 1, 1),
      );
    });
  });

  group('Period', () {
    const today = CalendarDate(2026, 11, 30);

    test('últimos 7 dias inclui hoje', () {
      final span = const LastDays(7).resolve(today);
      expect(span.first, const CalendarDate(2026, 11, 24));
      expect(span.days, 7);
    });

    test('mês atual começa no dia 1', () {
      expect(
        const CurrentMonth().resolve(today),
        const DateSpan(CalendarDate(2026, 11, 1), today),
      );
    });

    test('intervalo personalizado corrige ordem e limita duração', () {
      const a = CalendarDate(2026, 1, 1);
      const b = CalendarDate(2026, 1, 5);
      expect(const CustomPeriod(b, a).resolve(today), const DateSpan(a, b));
      expect(
        const CustomPeriod(a, CalendarDate(2030, 1, 1)).resolve(today).days,
        CustomPeriod.maxDays,
      );
    });

    test('tudo não tem limite', () {
      expect(
        PeriodResolver(FakeClock(), const FakeZone()).range(const AllTime()),
        isNull,
      );
    });

    test('hoje segue o fuso local, não o UTC', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 1, 2, 59));
      final resolver = PeriodResolver(clock, const FakeZone());
      expect(resolver.today, today);
      clock.now = DateTime.utc(2026, 12, 1, 3);
      expect(resolver.today, const CalendarDate(2026, 12, 1));
    });

    test('dia em UTC-3 vai de 03:00Z a 03:00Z', () {
      expect(
        const DateSpan(today, today).toUtc(const FakeZone()),
        UtcRange(DateTime.utc(2026, 11, 30, 3), DateTime.utc(2026, 12, 1, 3)),
      );
    });

    test('dias de mudança de horário têm 23 e 25 horas', () {
      final zone = FakeZone(
        dstStart: DateTime.utc(2026, 10, 18, 3),
        dstEnd: DateTime.utc(2026, 11, 15, 2),
      );
      Duration length(CalendarDate day) {
        final range = DateSpan(day, day).toUtc(zone);
        return range.end.difference(range.start);
      }

      // Início: 00:00 vira 01:00. Fim: 24:00 volta para 23:00.
      expect(length(const CalendarDate(2026, 10, 18)).inHours, 23);
      expect(length(const CalendarDate(2026, 11, 14)).inHours, 25);
      expect(length(const CalendarDate(2026, 11, 1)).inHours, 24);
    });

    test('DeviceZone é reversível', () {
      const zone = DeviceZone();
      final start = zone.startOfDayUtc(today);
      expect(start.isUtc, isTrue);
      expect(zone.dateOf(start), today);
      expect(zone.toLocal(start).isUtc, isFalse);
    });
  });

  group('Env', () {
    test('dev não exige chave', () {
      expect(Env.parse(environment: 'dev', apiKey: '').isDev, isTrue);
    });

    test('flavor prod não aceita dados simulados', () {
      expect(
        () => Env.parse(environment: 'dev', apiKey: '', flavor: 'prod'),
        throwsA(isA<EnvException>()),
      );
      expect(
        Env.parse(environment: 'dev', apiKey: '', flavor: 'dev').stage,
        'dev',
      );
      expect(
        Env.parse(
          environment: 'remote',
          apiKey: 'CG-ficticia',
          flavor: 'prod',
        ).stage,
        'prod',
      );
    });

    test('SENTRY_DSN é opcional, mas validado', () {
      expect(Env.parse(environment: 'dev', apiKey: '').sentryDsn, isEmpty);
      expect(
        Env.parse(
          environment: 'dev',
          apiKey: '',
          sentryDsn: ' https://abc@o1.ingest.sentry.io/2 ',
        ).sentryDsn,
        'https://abc@o1.ingest.sentry.io/2',
      );
      for (final dsn in [
        'http://abc@sentry.io/1',
        'https://sentry.io/1',
        'x',
      ]) {
        expect(
          () => Env.parse(environment: 'dev', apiKey: '', sentryDsn: dsn),
          throwsA(isA<EnvException>()),
          reason: dsn,
        );
      }
    });

    test('remote exige chave válida', () {
      for (final key in ['', 'abc', 'chave com espaco', 'x\r\nHeader: y']) {
        expect(
          () => Env.parse(environment: 'remote', apiKey: key),
          throwsA(isA<EnvException>()),
        );
      }
      expect(
        Env.parse(environment: 'remote', apiKey: ' CG-ficticia ').apiKey,
        'CG-ficticia',
      );
    });

    test('ambiente desconhecido falha sem expor a chave', () {
      try {
        Env.parse(environment: 'x', apiKey: 'CG-segredo');
        fail('deveria falhar');
      } on EnvException catch (error) {
        expect('$error', isNot(contains('CG-segredo')));
      }
    });
  });
}
