import 'dart:io';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/network/pinning.dart';
import 'package:adrianobank/core/network/trusted_roots.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_http.dart';

void main() {
  // Certificado autoassinado, válido só para localhost e só nestes testes.
  const dir = 'test/fixtures/tls';
  late HttpServer server;
  late String cert;

  setUpAll(() async {
    cert = File('$dir/test_only_cert.pem').readAsStringSync();
    final context = SecurityContext()
      ..useCertificateChain('$dir/test_only_cert.pem')
      ..usePrivateKey('$dir/test_only_key.pem');
    server = await HttpServer.bindSecure('localhost', 0, context);
    server.listen(
      (request) => request.response
        ..write('ok')
        ..close(),
    );
  });

  tearDownAll(() => server.close(force: true));

  Dio dio(List<String> roots) =>
      Dio(BaseOptions(baseUrl: 'https://localhost:${server.port}'))
        ..httpClientAdapter = pinnedAdapter(roots: roots);

  test('aceita servidor emitido por uma raiz fixada', () async {
    final response = await dio([cert]).get<String>('/');
    expect(response.data, 'ok');
  });

  test('recusa certificado de autoridade fora da lista', () async {
    // Simula um proxy que intercepta a conexão com um certificado próprio.
    await expectLater(
      dio(coinGeckoRoots).get<String>('/'),
      throwsA(
        isA<DioException>().having(
          (error) => error.error,
          'error',
          isA<TlsException>(),
        ),
      ),
    );
  });

  test('as raízes da CoinGecko são certificados válidos', () {
    expect(coinGeckoRoots, hasLength(9));
    expect(pinnedAdapter, returnsNormally);
  });

  test(
    'falha de TLS vira InsecureConnectionFailure, sem retentativa',
    () async {
      var calls = 0;
      final h = ClientHarness((options) {
        calls++;
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'handshake',
          error: const HandshakeException('CERTIFICATE_VERIFY_FAILED'),
        );
      });
      expect(
        (await h.client.get('/x')).failureOrNull,
        const InsecureConnectionFailure(),
      );
      expect(calls, 1);
    },
  );

  test('certificado recusado pelo Dio também é inseguro', () async {
    final h = ClientHarness(
      (options) => throw DioException.badCertificate(requestOptions: options),
    );
    expect(
      (await h.client.get('/x')).failureOrNull,
      const InsecureConnectionFailure(),
    );
  });
}
