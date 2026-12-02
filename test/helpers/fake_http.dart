import 'dart:async';
import 'dart:convert';

import 'package:adrianobank/core/network/api_client.dart';
import 'package:adrianobank/core/network/connectivity.dart';
import 'package:adrianobank/core/network/retry_policy.dart';
import 'package:adrianobank/core/observability/observability.dart';
import 'package:dio/dio.dart';

import 'fakes.dart';

class FakeConnectivity implements ConnectivityMonitor {
  bool online = true;
  final StreamController<bool> changes = StreamController<bool>.broadcast();

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> watch() => changes.stream;
}

typedef Handler = FutureOr<ResponseBody> Function(RequestOptions options);

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  Handler handler;
  final List<RequestOptions> requests = [];
  int cancelled = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    unawaited(cancelFuture?.then((_) => cancelled++));
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(
  Object? body, {
  int status = 200,
  Map<String, String> headers = const {},
}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    'content-type': ['application/json'],
    for (final entry in headers.entries) entry.key: [entry.value],
  },
);

class ClientHarness {
  ClientHarness(
    Handler handler, {
    ErrorReporter reporter = const SilentReporter(),
  }) : adapter = FakeAdapter(handler) {
    client = ApiClient(
      dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
      connectivity: connectivity,
      clock: clock,
      retry: RetryPolicy(),
      sleep: (duration) async => sleeps.add(duration),
      reporter: reporter,
    );
  }

  final FakeAdapter adapter;
  final FakeClock clock = FakeClock();
  final FakeConnectivity connectivity = FakeConnectivity();
  final List<Duration> sleeps = [];
  late final ApiClient client;
}
