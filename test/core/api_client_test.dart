import 'dart:async';
import 'dart:math';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/network/retry_policy.dart';
import 'package:adrianobank/core/result/cancel_signal.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_http.dart';

void main() {
  Object? value(Result<Object?> result) => result.fold((v) => v, (_) => null);

  test('retorna o corpo JSON', () async {
    final h = ClientHarness((_) => json({'a': 1}));
    expect(value(await h.client.get('/x')), {'a': 1});
  });

  group('deduplicação', () {
    test('requisições iguais simultâneas viram uma', () async {
      final gate = Completer<ResponseBody>();
      final h = ClientHarness((_) => gate.future);
      final both = Future.wait([h.client.get('/x'), h.client.get('/x')]);
      await pumpEventQueue();
      gate.complete(json(1));
      await both;
      expect(h.adapter.requests, hasLength(1));
    });

    test('query diferente não é duplicata', () async {
      final h = ClientHarness((_) => json(1));
      await Future.wait([
        h.client.get('/x', query: {'a': '1'}),
        h.client.get('/x', query: {'a': '2'}),
      ]);
      expect(h.adapter.requests, hasLength(2));
    });

    test('depois de concluída, busca de novo', () async {
      final h = ClientHarness((_) => json(1));
      await h.client.get('/x');
      await h.client.get('/x');
      expect(h.adapter.requests, hasLength(2));
    });
  });

  group('cancelamento', () {
    test('um cancela, o outro recebe a resposta', () async {
      final gate = Completer<ResponseBody>();
      final h = ClientHarness((_) => gate.future);
      final cancel = CancelSignal();
      final first = h.client.get('/x', cancel: cancel);
      final second = h.client.get('/x', cancel: CancelSignal());
      await pumpEventQueue();
      cancel.cancel();
      expect((await first).failureOrNull, const CancelledFailure());
      expect(h.adapter.cancelled, 0);
      gate.complete(json(7));
      expect(value(await second), 7);
    });

    test('quando ninguém aguarda, a rede é interrompida', () async {
      final h = ClientHarness((_) => Completer<ResponseBody>().future);
      final cancel = CancelSignal();
      final pending = h.client.get('/x', cancel: cancel);
      await pumpEventQueue();
      cancel.cancel();
      expect((await pending).failureOrNull, const CancelledFailure());
      await pumpEventQueue();
      expect(h.adapter.cancelled, 1);
    });

    test('sinal já cancelado nem chega à rede', () async {
      final h = ClientHarness((_) => json(1));
      await h.client.get('/x', cancel: CancelSignal()..cancel());
      expect(h.adapter.requests, isEmpty);
    });
  });

  group('retentativa', () {
    test('429 usa backoff exponencial e se recupera', () async {
      var calls = 0;
      final h = ClientHarness(
        (_) => ++calls < 4 ? json({}, status: 429) : json('ok'),
      );
      expect(value(await h.client.get('/x')), 'ok');
      expect(h.sleeps, hasLength(3));
      for (final (index, base) in [1000, 2000, 4000].indexed) {
        expect(
          h.sleeps[index].inMilliseconds,
          inInclusiveRange(base * 0.8, base * 1.2),
        );
      }
    });

    test('respeita Retry-After em segundos', () async {
      var calls = 0;
      final h = ClientHarness(
        (_) => ++calls == 1
            ? json({}, status: 429, headers: {'retry-after': '7'})
            : json('ok'),
      );
      await h.client.get('/x');
      expect(h.sleeps, [const Duration(seconds: 7)]);
    });

    test('respeita Retry-After em data HTTP', () async {
      var calls = 0;
      final h = ClientHarness(
        (_) => ++calls == 1
            ? json(
                {},
                status: 503,
                headers: {'retry-after': 'Mon, 30 Nov 2026 15:00:05 GMT'},
              )
            : json('ok'),
      );
      await h.client.get('/x');
      expect(h.sleeps, [const Duration(seconds: 5)]);
    });

    test('Retry-After longo desiste na hora e pausa a fonte', () async {
      final h = ClientHarness(
        (_) => json({}, status: 429, headers: {'retry-after': '120'}),
      );
      expect(
        (await h.client.get('/x')).failureOrNull,
        const RateLimitFailure(retryAfter: Duration(seconds: 120)),
      );
      expect(h.sleeps, isEmpty);
      h.clock.now = h.clock.now.add(const Duration(seconds: 119));
      await h.client.get('/x');
      expect(h.adapter.requests, hasLength(1));
      h.clock.now = h.clock.now.add(const Duration(seconds: 2));
      await h.client.get('/x');
      expect(h.adapter.requests, hasLength(2));
    });

    test('esgotado, pausa 60 s sem chamar a rede', () async {
      final h = ClientHarness((_) => json({}, status: 500));
      expect((await h.client.get('/x')).failureOrNull, const ServerFailure());
      expect(h.adapter.requests, hasLength(4));
      await h.client.get('/outra');
      expect(h.adapter.requests, hasLength(4));
    });

    for (final (status, failure) in const [
      (400, InvalidDataFailure()),
      (401, UnauthorizedFailure()),
      (403, UnauthorizedFailure()),
      (404, InvalidDataFailure()),
    ]) {
      test('$status não é repetido', () async {
        final h = ClientHarness((_) => json({}, status: status));
        expect((await h.client.get('/x')).failureOrNull, failure);
        expect(h.adapter.requests, hasLength(1));
      });
    }

    test('timeout é repetido e não gera pausa', () async {
      final h = ClientHarness(
        (options) => throw DioException.connectionTimeout(
          timeout: Duration.zero,
          requestOptions: options,
        ),
      );
      expect((await h.client.get('/x')).failureOrNull, const TimeoutFailure());
      await h.client.get('/x');
      expect(h.adapter.requests, hasLength(8));
    });

    test('408 vira timeout', () async {
      final h = ClientHarness((_) => json({}, status: 408));
      expect((await h.client.get('/x')).failureOrNull, const TimeoutFailure());
    });

    test('rede instável: cai uma vez e volta', () async {
      var calls = 0;
      final h = ClientHarness((options) {
        if (++calls == 1) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'reset',
          );
        }
        return json('ok');
      });
      expect(value(await h.client.get('/x')), 'ok');
    });
  });

  test('sem conexão falha sem tocar na rede', () async {
    final h = ClientHarness((_) => json(1))..connectivity.online = false;
    expect((await h.client.get('/x')).failureOrNull, const NetworkFailure());
    expect(h.adapter.requests, isEmpty);
  });

  test('JSON malformado vira InvalidDataFailure', () async {
    final h = ClientHarness(
      (_) => ResponseBody.fromString(
        '{quebrado',
        200,
        headers: {
          'content-type': ['application/json'],
        },
      ),
    );
    expect(
      (await h.client.get('/x')).failureOrNull,
      const InvalidDataFailure(),
    );
  });

  test('exceção inesperada não escapa', () async {
    final h = ClientHarness((_) => throw StateError('x'));
    expect((await h.client.get('/x')).failureOrNull, const UnexpectedFailure());
  });

  test('RetryPolicy é determinística com Random fixo', () {
    Duration delay() => RetryPolicy(random: Random(1)).delayFor(2);
    expect(delay(), delay());
  });
}
