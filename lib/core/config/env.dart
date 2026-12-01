/// Ambiente de execução, definido por `--dart-define-from-file`.
enum AppEnvironment { dev, remote }

/// Configuração validada na inicialização. Não imprima [apiKey].
class Env {
  const Env({required this.environment, required this.apiKey});

  factory Env.fromDefines() => Env.parse(
    environment: const String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'remote',
    ),
    apiKey: const String.fromEnvironment('API_KEY'),
  );

  factory Env.parse({required String environment, required String apiKey}) {
    final parsed = AppEnvironment.values.asNameMap()[environment.trim()];
    if (parsed == null) {
      throw const EnvException('APP_ENV deve ser "dev" ou "remote".');
    }
    final key = apiKey.trim();
    if (parsed == AppEnvironment.remote &&
        !RegExp(r'^[A-Za-z0-9-]{8,128}$').hasMatch(key)) {
      throw const EnvException('API_KEY ausente ou inválida.');
    }
    return Env(environment: parsed, apiKey: key);
  }

  final AppEnvironment environment;
  final String apiKey;

  bool get isDev => environment == AppEnvironment.dev;
}

class EnvException implements Exception {
  const EnvException(this.message);

  final String message;

  @override
  String toString() =>
      '$message Execute com --dart-define-from-file=env/dev.json '
      'ou env/remote.json.';
}
