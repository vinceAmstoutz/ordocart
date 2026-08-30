// Enforces the per-package line-coverage thresholds declared in
// quality_gates.yaml.
//
// `flutter test --coverage` reports its own summary and exits zero regardless
// of the number, so the threshold has to be applied afterwards or it is not a
// gate at all.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'src/glob_match.dart';
import 'src/lcov.dart';
import 'src/workspace.dart';

Future<void> main(List<String> args) async {
  final Directory root = Directory.current;
  final YamlMap gates = loadYaml(
    File(p.join(root.path, 'quality_gates.yaml')).readAsStringSync(),
  ) as YamlMap;

  final YamlMap coverage = gates['coverage'] as YamlMap;
  final int defaultThreshold = coverage['default'] as int;
  final YamlMap perPackage = coverage['packages'] as YamlMap;
  final List<String> excluded = (coverage['exclude'] as YamlList)
      .map((Object? e) => e! as String)
      .toList();

  final List<WorkspacePackage> packages = readWorkspacePackages(root.path);

  var failed = false;
  final StringBuffer report = StringBuffer()
    ..writeln('')
    ..writeln('  Package               Covered    Total    Actual   Required')
    ..writeln('  ${'-' * 62}');

  for (final WorkspacePackage package in packages) {
    final File trace = File(p.join(package.path, 'coverage', 'lcov.info'));
    if (!trace.existsSync()) {
      // A package with no test directory produces no trace. That is only
      // acceptable when it genuinely has no source to cover.
      final int sources = countDartSources(package.path, excluded);
      if (sources == 0) {
        continue;
      }
      report.writeln(
        '  ${package.name.padRight(22)}no coverage trace for $sources source file(s)',
      );
      failed = true;
      continue;
    }

    final LcovSummary summary = summariseLcov(
      trace.readAsStringSync(),
      isExcluded: (String path) => matchesAnyGlob(path, excluded),
    );

    final int required = (perPackage[package.name] as int?) ?? defaultThreshold;

    if (summary.totalLines == 0) {
      continue;
    }

    final double actual = summary.percentage;
    final bool ok = actual >= required;
    failed = failed || !ok;

    report.writeln(
      '  ${package.name.padRight(20)}'
      '${summary.coveredLines.toString().padLeft(7)}'
      '${summary.totalLines.toString().padLeft(9)}'
      '${'${actual.toStringAsFixed(2)}%'.padLeft(10)}'
      '${'$required%'.padLeft(11)}'
      '  ${ok ? 'ok' : 'BELOW THRESHOLD'}',
    );
  }

  report.writeln('');
  stdout.write(report.toString());

  if (failed) {
    stderr.writeln('Coverage gate failed.');
    exitCode = 1;
    return;
  }
  stdout.writeln('Coverage gate passed.');
}
