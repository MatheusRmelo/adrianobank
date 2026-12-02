import 'package:adrianobank/core/config/env.dart';
import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/network/api_client.dart';
import 'package:adrianobank/core/observability/observability.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../helpers/fake_http.dart';

class _Reporter implements ErrorReporter {
  final List<Object> errors = [];

  @override
  void report(Object error, StackTrace stackTrace) => errors.add(error);
}

void main() {
  const env = Env(
    environment: AppEnvironment.remote,
    apiKey: 'CG-ficticia',
    flavor: 'prod',
    sentryDsn: 'https://chave@o1.ingest.sentry.io/2',
  );

  test('sem DSN nada é enviado', () {
    expect(
      reporterFor(const Env(environment: AppEnvironment.dev, apiKey: '')),
      isA<SilentReporter>(),
    );
    expect(reporterFor(env), isA<SentryReporter>());
  });

  test('configuração não coleta dados pessoais nem a tela', () {
    final options = SentryFlutterOptions();
    configureSentry(options, env);
    expect(options.dsn, env.sentryDsn);
    expect(options.environment, 'prod');
    expect(options.sendDefaultPii, isFalse);
    expect(options.attachScreenshot, isFalse);
    expect(options.attachViewHierarchy, isFalse);
    expect(options.enableUserInteractionBreadcrumbs, isFalse);
  });

  test('evento perde requisição, usuário e nome do aparelho', () {
    final event = SentryEvent(
      request: SentryRequest(headers: {'x-cg-demo-api-key': 'segredo'}),
      user: SentryUser(id: '42'),
      serverName: 'celular-da-ana',
    );
    final scrubbed = scrubEvent(event, Hint())!;
    expect(scrubbed.request, isNull);
    expect(scrubbed.user, isNull);
    expect(scrubbed.serverName, isNull);
  });

  test('breadcrumb perde mensagem, dados e a query da URL', () {
    final crumb = scrubBreadcrumb(
      Breadcrumb(
        message: 'buscou mercado',
        data: {'url': 'https://x.test/transactions?q=mercado', 'body': 'x'},
      ),
      Hint(),
    )!;
    expect(crumb.message, isNull);
    expect(crumb.data, {'url': 'https://x.test/transactions'});
  });

  group('ApiClient reporta só o inesperado', () {
    Future<List<Object>> run(Handler handler) async {
      final reporter = _Reporter();
      final h = ClientHarness(handler, reporter: reporter);
      await h.client.get('/coins', query: {'q': 'privado'});
      return reporter.errors;
    }

    test('resposta fora do contrato vai sem query', () async {
      final errors = await run((_) => json({}, status: 404));
      expect(errors.single, isA<ApiAnomaly>());
      expect(
        '${errors.single}',
        'ApiAnomaly(InvalidDataFailure em /coins, HTTP 404)',
      );
    });

    test('falta de rede e 429 não são reportados', () async {
      expect(
        await run(
          (options) => throw DioException.connectionError(
            requestOptions: options,
            reason: 'offline',
          ),
        ),
        isEmpty,
      );
      expect(await run((_) => json({}, status: 429)), isEmpty);
    });

    test('falha inesperada também é reportada', () async {
      final errors = await run((_) => throw StateError('bug'));
      expect(errors.single, isA<ApiAnomaly>());
      expect(const UnexpectedFailure(), isA<Failure>());
    });
  });
}
