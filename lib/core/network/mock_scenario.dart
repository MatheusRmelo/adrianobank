import 'dart:convert';

import 'package:dio/dio.dart';

enum MockScenario { normal, slow, rateLimited, serverError, malformed, offline }

/// Cenário simulado, alterável em tempo de execução no ambiente dev.
class MockController {
  MockScenario scenario = MockScenario.normal;
}

/// Adaptador HTTP local: todo o pipeline do cliente continua real.
abstract class MockAdapter implements HttpClientAdapter {
  MockAdapter(this.controller);

  final MockController controller;

  Object? handle(Uri uri);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    switch (controller.scenario) {
      case MockScenario.offline:
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline simulado',
        );
      case MockScenario.rateLimited:
        return _json({'error': 'rate limit'}, 429);
      case MockScenario.serverError:
        return _json({'error': 'server'}, 500);
      case MockScenario.malformed:
        return _json(['inesperado'], 200);
      case MockScenario.slow:
        await Future<void>.delayed(const Duration(seconds: 3));
      case MockScenario.normal:
        break;
    }
    final body = handle(options.uri);
    return body == null ? _json({'error': 'not found'}, 404) : _json(body, 200);
  }

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
