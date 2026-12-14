// Mutation testing gate.
//
// Coverage says a line ran; mutation testing says a test would notice if that
// line were wrong. For every package listed under `mutation` in
// quality_gates.yaml, this mutates its lib/ with mutation_test's builtin
// operators, runs the package suite against each mutant, and fails when the
// Mutation Score Indicator falls below the package's minMsi.
//
// The thresholds stay in quality_gates.yaml; the XML mutation_test needs is
// generated from them, so there is exactly one place to raise a bar.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _reportRoot = 'build/mutation';

Future<void> main(List<String> args) async {
  final gates =
      loadYaml(File('quality_gates.yaml').readAsStringSync()) as YamlMap;
  final packages = (gates['mutation'] as YamlMap)['packages'] as YamlMap;

  var failed = false;
  for (final entry in packages.entries) {
    final name = entry.key as String;
    final minMsi = (entry.value as YamlMap)['minMsi'] as num;
    failed = !await _mutate(name, minMsi) || failed;
  }

  if (failed) {
    stderr.writeln('Mutation gate failed. Reports are under $_reportRoot/.');
    exitCode = 1;
  }
}

Future<bool> _mutate(String package, num minMsi) async {
  final packagePath = p.join('packages', package);
  final reportDir = p.join(_reportRoot, package);
  final config = File(p.join(_reportRoot, '$package.xml'))
    ..createSync(recursive: true)
    ..writeAsStringSync(_configFor(packagePath, minMsi));

  stdout.writeln('Mutating $packagePath (minimum MSI $minMsi%)...');
  final process = await Process.start('dart', <String>[
    'run',
    'mutation_test',
    config.path,
    '--output',
    reportDir,
    '--format',
    'all',
  ], mode: ProcessStartMode.inheritStdio);
  return await process.exitCode == 0;
}

String _configFor(String packagePath, num minMsi) =>
    '''
<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <directories>
    <directory recursive="true">$packagePath/lib
      <matching pattern="\\.dart\$"/>
    </directory>
  </directories>
  <commands>
    <command group="test" expected-return="0" working-directory="$packagePath" timeout="300">dart test</command>
  </commands>
  <threshold failure="$minMsi">
    <rating over="99" name="A"/>
    <rating over="0" name="F"/>
  </threshold>
</mutations>
''';
