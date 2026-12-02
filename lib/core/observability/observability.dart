import 'dart:async';

import 'package:sentry_flutter/sentry_flutter.dart';

import '../config/env.dart';

/// Registra erros que ninguém esperava (ex.: resposta fora do contrato).
/// Falhas esperadas, como falta de rede, não são enviadas.
abstract interface class ErrorReporter {
  void report(Object error, StackTrace stackTrace);
}

class SilentReporter implements ErrorReporter {
  const SilentReporter();

  @override
  void report(Object error, StackTrace stackTrace) {}
}

class SentryReporter implements ErrorReporter {
  const SentryReporter();

  @override
  void report(Object error, StackTrace stackTrace) =>
      unawaited(Sentry.captureException(error, stackTrace: stackTrace));
}

/// Sem DSN, nada é enviado.
ErrorReporter reporterFor(Env env) =>
    env.sentryDsn.isEmpty ? const SilentReporter() : const SentryReporter();

/// Liga o Sentry quando há DSN e roda o app dentro dele, que passa a
/// capturar também os erros não tratados do Flutter e da plataforma.
Future<void> runObserved(Env env, FutureOr<void> Function() appRunner) async {
  if (env.sentryDsn.isEmpty) return appRunner();
  await SentryFlutter.init(
    (options) => configureSentry(options, env),
    appRunner: appRunner,
  );
}

/// Um app financeiro não envia nada que identifique a pessoa ou o que ela vê.
void configureSentry(SentryFlutterOptions options, Env env) {
  options
    ..dsn = env.sentryDsn
    ..environment = env.stage
    ..sendDefaultPii = false
    // Captura de tela e árvore de widgets mostrariam saldo e transações.
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    // Toques registram rótulos de botões e textos da tela.
    ..enableUserInteractionBreadcrumbs = false
    ..tracesSampleRate = 0.2
    ..beforeSend = scrubEvent
    ..beforeBreadcrumb = scrubBreadcrumb;
}

/// Remove requisição (headers com a chave, corpo e busca), usuário e nome do
/// aparelho.
SentryEvent? scrubEvent(SentryEvent event, Hint hint) => event
  ..request = null
  ..user = null
  ..serverName = null;

/// Só ficam o tipo e a categoria; mensagens e dados podem ter texto digitado.
Breadcrumb? scrubBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
  if (breadcrumb == null) return null;
  final url = breadcrumb.data?['url'];
  return breadcrumb
    ..message = null
    ..data = {if (url is String) 'url': url.split('?').first};
}
