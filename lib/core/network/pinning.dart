import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import 'trusted_roots.dart';

/// Aceita só certificados emitidos pelas [roots], e não por qualquer
/// autoridade instalada no aparelho: um proxy com certificado próprio (rede
/// corporativa, Wi-Fi malicioso) não consegue ler a chave nem as respostas.
///
/// Fixa as autoridades, não o certificado do servidor: ele é trocado a cada
/// poucos meses e o app pararia de funcionar.
HttpClientAdapter pinnedAdapter({List<String> roots = coinGeckoRoots}) {
  final context = SecurityContext(withTrustedRoots: false);
  for (final root in roots) {
    context.setTrustedCertificatesBytes(root.codeUnits);
  }
  return IOHttpClientAdapter(
    createHttpClient: () => HttpClient(context: context)
      // Nunca aceitar um certificado recusado.
      ..badCertificateCallback = (_, _, _) => false,
  );
}
