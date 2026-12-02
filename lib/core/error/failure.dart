import 'package:equatable/equatable.dart';

/// Falhas esperadas. A interface nunca recebe exceções cruas.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

class NetworkFailure extends Failure {
  const NetworkFailure();
}

class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

class RateLimitFailure extends Failure {
  const RateLimitFailure({this.retryAfter});

  final Duration? retryAfter;

  @override
  List<Object?> get props => [retryAfter];
}

/// Certificado fora das autoridades fixadas: possível interceptação.
class InsecureConnectionFailure extends Failure {
  const InsecureConnectionFailure();
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

class ServerFailure extends Failure {
  const ServerFailure();
}

class InvalidDataFailure extends Failure {
  const InvalidDataFailure();
}

class CacheFailure extends Failure {
  const CacheFailure();
}

/// A requisição deixou de interessar; a interface deve ignorá-la.
class CancelledFailure extends Failure {
  const CancelledFailure();
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
