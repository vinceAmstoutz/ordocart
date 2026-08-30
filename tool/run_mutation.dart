// Mutation testing gate for the domain package.
//
// STATUS: not yet wired. This script fails on purpose.
//
// Dart has no equivalent of Infection with a comparable track record, and the
// candidate tooling has not been evaluated against this workspace yet. Rather
// than ship a step that exits zero and looks like a gate, this exits non-zero
// until the real thing is in place — a red check is honest, a green no-op is
// not.
//
// Wiring it up is tracked as a blocking issue on the repository. When the tool
// is chosen, this script must: run it over packages/domain, parse the reported
// Mutation Score Indicator, and fail below the minMsi in quality_gates.yaml.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

Future<void> main(List<String> args) async {
  final YamlMap gates = loadYaml(
    File(p.join(Directory.current.path, 'quality_gates.yaml')).readAsStringSync(),
  ) as YamlMap;

  final YamlMap packages =
      (gates['mutation'] as YamlMap)['packages'] as YamlMap;

  stderr
    ..writeln('Mutation gate is declared but not yet implemented.')
    ..writeln('')
    ..writeln('Configured thresholds:');
  for (final MapEntry<dynamic, dynamic> entry in packages.entries) {
    final YamlMap config = entry.value as YamlMap;
    stderr.writeln('  ${entry.key}: minMsi ${config['minMsi']}%');
  }
  stderr
    ..writeln('')
    ..writeln('This step fails deliberately so the gap stays visible on every')
    ..writeln('pull request. Removing this check without implementing the gate')
    ..writeln('is not an acceptable resolution.');

  exitCode = 1;
}
