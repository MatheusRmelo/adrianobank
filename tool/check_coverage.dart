import 'dart:io';

/// Falha se domínio ou ViewModels ficarem abaixo do mínimo (padrão: 70%).
/// Uso: dart run tool/check_coverage.dart [minimo]
void main(List<String> args) {
  final minimum = args.isEmpty ? 70.0 : double.parse(args.first);
  final groups = <String, RegExp>{
    'Domínio': RegExp(r'lib/(features/[^/]+/domain|core/(money|time))/'),
    'ViewModels': RegExp(r'lib/features/.*_(bloc|cubit)\.dart$'),
    'Dados': RegExp(r'lib/(features/[^/]+/data|core/(network|database))/'),
    'Total': RegExp('^lib/'),
  };
  final enforced = {'Domínio', 'ViewModels'};
  final found = <String, int>{};
  final hit = <String, int>{};

  var current = '';
  for (final line in File('coverage/lcov.info').readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3).replaceAll(r'\', '/');
    } else if (line.startsWith('DA:') && !current.endsWith('.g.dart')) {
      final covered = int.parse(line.substring(3).split(',')[1]) > 0;
      groups.forEach((name, pattern) {
        if (!pattern.hasMatch(current)) return;
        found[name] = (found[name] ?? 0) + 1;
        if (covered) hit[name] = (hit[name] ?? 0) + 1;
      });
    }
  }

  var failed = false;
  final report = StringBuffer(
    '| Camada | Linhas | Cobertura |\n|---|---|---|\n',
  );
  for (final name in groups.keys) {
    final total = found[name] ?? 0;
    final covered = hit[name] ?? 0;
    final percent = total == 0 ? 0.0 : covered * 100 / total;
    report.writeln(
      '| $name | $covered/$total | ${percent.toStringAsFixed(1)}% |',
    );
    if (enforced.contains(name) && percent < minimum) failed = true;
  }
  stdout.write(report);
  File('coverage/summary.md').writeAsStringSync('$report');
  if (failed) {
    stderr.writeln('Cobertura abaixo de $minimum%.');
    exitCode = 1;
  }
}
