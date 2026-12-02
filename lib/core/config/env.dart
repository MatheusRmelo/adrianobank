import 'package:flutter/services.dart' show appFlavor;

/// Ambiente de execução, definido por `--dart-define-from-file`.
enum AppEnvironment { dev, remote }

/// Configuração validada na inicialização. Não imprima [apiKey] nem
/// [sentryDsn].
class Env {
  const Env({
    required this.environment,
    required this.apiKey,
    this.flavor,
    this.sentryDsn = '',
  });

  factory Env.fromDefines() => Env.parse(
    environment: const String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'remote',
    ),
    apiKey: const String.fromEnvironment('API_KEY'),
    flavor: appFlavor,
    sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
  );

  factory Env.parse({
    required String environment,
    required String apiKey,
    String? flavor,
    String sentryDsn = '',
  }) {
    final parsed = AppEnvironment.values.asNameMap()[environment.trim()];
    if (parsed == null) {
      throw const EnvException('APP_ENV deve ser "dev" ou "remote".');
    }
    final key = apiKey.trim();
    if (parsed == AppEnvironment.remote &&
        !RegExp(r'^[A-Za-z0-9-]{8,128}$').hasMatch(key)) {
      throw const EnvException('API_KEY ausente ou inválida.');
    }
    // O APK de produção nunca sai com cotações simuladas.
    if (flavor == 'prod' && parsed != AppEnvironment.remote) {
      throw const EnvException('O flavor prod exige APP_ENV "remote".');
    }
    final dsn = sentryDsn.trim();
    final uri = Uri.tryParse(dsn);
    if (dsn.isNotEmpty &&
        (uri == null || uri.scheme != 'https' || uri.userInfo.isEmpty)) {
      throw const EnvException('SENTRY_DSN inválido.');
    }
    return Env(
      environment: parsed,
      apiKey: key,
      flavor: flavor,
      sentryDsn: dsn,
    );
  }

  final AppEnvironment environment;
  final String apiKey;

  /// Flavor Android (`dev` ou `prod`); nulo em plataformas sem flavor.
  final String? flavor;

  /// Vazio desliga o envio de erros.
  final String sentryDsn;

  bool get isDev => environment == AppEnvironment.dev;

  /// Nome do ambiente no Sentry.
  String get stage => flavor ?? environment.name;
}

class EnvException implements Exception {
  const EnvException(this.message);

  final String message;

  @override
  String toString() =>
      '$message Execute com --dart-define-from-file=env/dev.json '
      'ou env/remote.json.';
}
