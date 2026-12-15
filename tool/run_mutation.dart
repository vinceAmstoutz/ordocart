// Mutation testing gate.
//
// Coverage says a line ran; mutation testing says a test would notice if that
// line were wrong. For every package listed under `mutation` in
// quality_gates.yaml, this mutates its lib/ with mutation_test's builtin
// operators, runs the package suite against each mutant, and fails when the
// Mutation Score Indicator falls below the package's minMsi.
//
// Mutants are written into a throwaway copy of the workspace, never into the
// checkout itself: an interrupted run must not leave a mutant behind in the
// sources someone is about to commit.
//
// The thresholds stay in quality_gates.yaml; the XML mutation_test needs is
// generated from them, so there is exactly one place to raise a bar.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _reportRoot = 'build/mutation';

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final sandbox = Directory.systemTemp.createTempSync('mutation_');
  try {
    await _copyWorkspace(root, sandbox.path);
    await _run(root, sandbox.path);
  } finally {
    sandbox.deleteSync(recursive: true);
  }
}

Future<void> _copyWorkspace(String from, String to) async {
  const copyTracked =
      'git ls-files -z --cached --others --exclude-standard '
      r'| xargs -0 cp --parents -t "$1"';
  final result = await Process.run('bash', <String>[
    '-c',
    copyTracked,
    'copy',
    to,
  ], workingDirectory: from);
  if (result.exitCode != 0) {
    throw ProcessException('cp', const <String>[], '${result.stderr}');
  }
  await Process.run('dart', <String>['pub', 'get'], workingDirectory: to);
}

Future<void> _run(String root, String sandbox) async {
  final gates =
      loadYaml(File('quality_gates.yaml').readAsStringSync()) as YamlMap;
  final packages = (gates['mutation'] as YamlMap)['packages'] as YamlMap;

  var failed = false;
  for (final entry in packages.entries) {
    final name = entry.key as String;
    final minMsi = (entry.value as YamlMap)['minMsi'] as num;
    failed = !await _mutate(root, sandbox, name, minMsi) || failed;
  }

  if (failed) {
    stderr.writeln('Mutation gate failed. Reports are under $_reportRoot/.');
    exitCode = 1;
  }
}

Future<bool> _mutate(
  String root,
  String sandbox,
  String package,
  num minMsi,
) async {
  final packagePath = p.join('packages', package);
  final reportDir = p.join(root, _reportRoot, package);
  final config = File(p.join(root, _reportRoot, '$package.xml'))
    ..createSync(recursive: true)
    ..writeAsStringSync(_configFor(packagePath, minMsi));

  stdout.writeln('Mutating $packagePath (minimum MSI $minMsi%)...');
  final process = await Process.start(
    'dart',
    <String>[
      'run',
      'mutation_test',
      config.path,
      '--output',
      reportDir,
      // HTML only: the report is read by people, from the CI artifact. The
      // XML and Markdown formats `all` would add are deprecated.
      '--format',
      'html',
    ],
    workingDirectory: sandbox,
    mode: ProcessStartMode.inheritStdio,
  );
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
