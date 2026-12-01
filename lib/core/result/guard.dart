import 'dart:async';

import '../error/failure.dart';
import 'result.dart';

/// Fronteira do cache: nenhuma exceção do banco passa daqui.
Future<Result<T>> guardCache<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on Object {
    return const Err(CacheFailure());
  }
}

Stream<Result<T>> guardCacheStream<T>(Stream<T> source) => source.transform(
  StreamTransformer.fromHandlers(
    handleData: (value, sink) => sink.add(Ok(value)),
    handleError: (_, _, sink) => sink.add(const Err(CacheFailure())),
  ),
);
