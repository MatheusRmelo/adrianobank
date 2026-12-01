import 'dart:math';

/// Backoff exponencial com jitter: 1, 2, 4 s (± 20%).
class RetryPolicy {
  RetryPolicy({
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 1),
    this.maxRetryAfter = const Duration(seconds: 10),
    this.cooldown = const Duration(seconds: 60),
    Random? random,
  }) : _random = random ?? Random();

  final int maxRetries;
  final Duration baseDelay;

  /// Acima disto não vale manter a tela esperando: falha e entra em pausa.
  final Duration maxRetryAfter;
  final Duration cooldown;
  final Random _random;

  Duration delayFor(int attempt, {Duration? retryAfter}) {
    if (retryAfter != null) return retryAfter;
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return baseDelay * (pow(2, attempt) * jitter).toDouble();
  }
}
