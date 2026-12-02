import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../error/failure.dart';
import '../observability/observability.dart';
import '../result/cancel_signal.dart';
import '../result/result.dart';
import '../time/clock.dart';
import 'connectivity.dart';
import 'retry_policy.dart';

typedef Sleep = Future<void> Function(Duration duration);

/// GET em JSON com deduplicação, cancelamento, retentativa e pausa por fonte.
class ApiClient {
  ApiClient({
    required Dio dio,
    required this._connectivity,
    required this._clock,
    RetryPolicy? retry,
    Sleep? sleep,
    this._reporter = const SilentReporter(),
  }) : assert(dio.options.baseUrl.startsWith('https://')),
       _dio = dio,
       _retry = retry ?? RetryPolicy(),
       _sleep = sleep ?? Future<void>.delayed;

  final Dio _dio;
  final ConnectivityMonitor _connectivity;
  final Clock _clock;
  final RetryPolicy _retry;
  final Sleep _sleep;
  final ErrorReporter _reporter;

  final Map<String, _Flight> _flights = {};
  DateTime? _blockedUntil;

  Future<Result<Object?>> get(
    String path, {
    Map<String, String> query = const {},
    CancelSignal? cancel,
  }) async {
    if (cancel?.isCancelled ?? false) return const Err(CancelledFailure());

    final key = Uri(path: path, queryParameters: query).toString();
    final flight = _flights.putIfAbsent(key, () {
      final created = _Flight();
      created.result = _execute(path, query, created.token).whenComplete(() {
        if (identical(_flights[key], created)) _flights.remove(key);
      });
      return created;
    });

    flight.waiters++;
    if (cancel == null) return flight.result;

    final cancelled = cancel.whenCancelled.then<Result<Object?>>((_) {
      // Só interrompe a rede quando ninguém mais aguarda a resposta.
      if (--flight.waiters == 0) {
        if (identical(_flights[key], flight)) _flights.remove(key);
        flight.token.cancel();
      }
      return const Err(CancelledFailure());
    });
    return Future.any([flight.result, cancelled]);
  }

  Future<Result<Object?>> _execute(
    String path,
    Map<String, String> query,
    CancelToken token,
  ) async {
    final blockedUntil = _blockedUntil;
    final now = _clock.nowUtc();
    if (blockedUntil != null && now.isBefore(blockedUntil)) {
      return Err(RateLimitFailure(retryAfter: blockedUntil.difference(now)));
    }

    for (var attempt = 0; ; attempt++) {
      if (token.isCancelled) return const Err(CancelledFailure());
      if (!await _connectivity.isOnline()) return const Err(NetworkFailure());

      try {
        final response = await _dio.get<Object?>(
          path,
          queryParameters: query,
          cancelToken: token,
        );
        return Ok(response.data);
      } on DioException catch (error) {
        final failure = _failureOf(error);
        _reportIfUnexpected(failure, error, path);
        final retryAfter = _retryAfterOf(error.response);
        final waitTooLong =
            retryAfter != null && retryAfter > _retry.maxRetryAfter;

        if (!_isRetryable(failure)) return Err(failure);
        if (attempt >= _retry.maxRetries || waitTooLong) {
          return Err(_giveUp(failure, retryAfter));
        }
        await Future.any([
          _sleep(_retry.delayFor(attempt, retryAfter: retryAfter)),
          token.whenCancel,
        ]);
      } on Object catch (error, stackTrace) {
        _reporter.report(
          ApiAnomaly(path: path, kind: '${error.runtimeType}'),
          stackTrace,
        );
        return const Err(UnexpectedFailure());
      }
    }
  }

  /// Contrato quebrado ou certificado recusado: a equipe precisa saber.
  /// Vai só o caminho e o tipo; nunca a query, os headers ou o corpo.
  void _reportIfUnexpected(Failure failure, DioException error, String path) {
    if (failure
        case InvalidDataFailure() ||
            UnexpectedFailure() ||
            InsecureConnectionFailure()) {
      _reporter.report(
        ApiAnomaly(
          path: path,
          kind: '${failure.runtimeType}',
          status: error.response?.statusCode,
        ),
        error.stackTrace,
      );
    }
  }

  Failure _giveUp(Failure failure, Duration? retryAfter) {
    // Só 429 e 5xx pausam: sem conexão, o usuário pode tentar na hora.
    if (failure is! RateLimitFailure && failure is! ServerFailure) {
      return failure;
    }
    final pause = retryAfter != null && retryAfter > _retry.cooldown
        ? retryAfter
        : _retry.cooldown;
    _blockedUntil = _clock.nowUtc().add(pause);
    return failure is RateLimitFailure
        ? RateLimitFailure(retryAfter: pause)
        : failure;
  }

  bool _isRetryable(Failure failure) => switch (failure) {
    RateLimitFailure() ||
    ServerFailure() ||
    TimeoutFailure() ||
    NetworkFailure() => true,
    _ => false,
  };

  Failure _failureOf(DioException error) => switch (error.type) {
    DioExceptionType.cancel => const CancelledFailure(),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure(),
    DioExceptionType.badCertificate => const InsecureConnectionFailure(),
    DioExceptionType.connectionError when error.error is TlsException =>
      const InsecureConnectionFailure(),
    DioExceptionType.connectionError => const NetworkFailure(),
    DioExceptionType.badResponse => switch (error.response?.statusCode) {
      429 => const RateLimitFailure(),
      401 || 403 => const UnauthorizedFailure(),
      408 => const TimeoutFailure(),
      final code? when code >= 500 => const ServerFailure(),
      _ => const InvalidDataFailure(),
    },
    _ => switch (error.error) {
      FormatException() => const InvalidDataFailure(),
      SocketException() || HttpException() => const NetworkFailure(),
      _ => const UnexpectedFailure(),
    },
  };

  /// Aceita segundos ou data HTTP.
  Duration? _retryAfterOf(Response<Object?>? response) {
    final raw = response?.headers.value('retry-after');
    if (raw == null) return null;
    final seconds = int.tryParse(raw);
    if (seconds != null) return seconds < 0 ? null : Duration(seconds: seconds);
    try {
      final wait = HttpDate.parse(raw).difference(_clock.nowUtc());
      return wait.isNegative ? Duration.zero : wait;
    } on Exception {
      return null;
    }
  }
}

class _Flight {
  final CancelToken token = CancelToken();
  late final Future<Result<Object?>> result;
  int waiters = 0;
}

/// Erro enviado ao monitoramento, sem dados da pessoa.
class ApiAnomaly implements Exception {
  const ApiAnomaly({required this.path, required this.kind, this.status});

  final String path;
  final String kind;
  final int? status;

  @override
  String toString() =>
      'ApiAnomaly($kind em $path${status == null ? '' : ', HTTP $status'})';
}
