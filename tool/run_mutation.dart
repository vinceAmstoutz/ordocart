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
//
// Usage:  dart run tool/run_mutation.dart [--since <ref>] [--package <name>]
//                                          [--list]
//
// --since mutates only the hand-written lib/ files changed since <ref>, and
// those whose tests changed, which is how a pull request is checked in minutes
// rather than the whole codebase; a package with none changed is skipped.
// --package mutates that package alone, so CI can run one job per package side
// by side. --list prints what would be mutated and mutates nothing.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _reportRoot = 'build/mutation';

Future<void> main(List<String> args) async {
  final since = args.contains('--since')
      ? args[args.indexOf('--since') + 1]
      : null;
  final only = args.contains('--package')
      ? args[args.indexOf('--package') + 1]
      : null;
  final scopes = await _scopes(since, only);
  if (only != null && scopes.isEmpty) {
    stderr.writeln('No package named $only in quality_gates.yaml.');
    exitCode = 64;
    return;
  }
  if (args.contains('--list')) {
    for (final scope in scopes) {
      scope.sources.forEach(stdout.writeln);
    }
    return;
  }

  final root = Directory.current.path;
  final sandbox = Directory.systemTemp.createTempSync('mutation_');
  try {
    await _copyWorkspace(root, sandbox.path);
    await _run(root, sandbox.path, scopes, since);
  } finally {
    sandbox.deleteSync(recursive: true);
  }
}

/// What to mutate in one package, and the bar its mutants must clear.
class _Scope {
  new(
    this.package,
    this.minMsi,
    this.command,
    this.sources, {
    required this.whole,
  });

  final String package;
  final num minMsi;
  final String command;

  /// The lib/ directory itself when [whole], else the files to mutate.
  final List<String> sources;
  final bool whole;

  String get path => p.join('packages', package);
}

Future<List<_Scope>> _scopes(String? since, String? only) async {
  final gates =
      loadYaml(File('quality_gates.yaml').readAsStringSync()) as YamlMap;
  final packages = (gates['mutation'] as YamlMap)['packages'] as YamlMap;
  return <_Scope>[
    for (final MapEntry(key: name as String, value: gate as YamlMap)
        in packages.entries)
      if (only == null || name == only) await _scope(name, gate, since),
  ];
}

Future<_Scope> _scope(String name, YamlMap gate, String? since) async {
  final package = p.join('packages', name);
  final lib = p.join(package, 'lib');
  final sources = since == null ? null : await _sourcesToMutate(package, since);
  return _Scope(
    name,
    gate['minMsi'] as num,
    gate['command'] as String? ?? 'dart test',
    sources ?? [lib],
    whole: sources == null,
  );
}

/// The hand-written lib/ files of [package] to mutate for the changes since
/// [since], or null when the whole of lib/ must be.
///
/// A changed source is mutated, and so is the source each changed or deleted
/// test covers: a pull request that only weakens a test changes no source,
/// yet lowers what the suite would catch. A test's source is the lib/ file
/// at the same path, directly or under lib/src/, without the `_test` suffix.
/// A changed test/ file that names no source, a shared fake for instance, can
/// weaken any test of the package, so the whole of lib/ is mutated.
Future<List<String>?> _sourcesToMutate(String package, String since) async {
  final lib = p.join(package, 'lib');
  final sources = <String>{
    for (final file in await _changed(lib, since, deleted: false))
      if (_handWritten.hasMatch(file)) file,
  };
  for (final test in await _changed(p.join(package, 'test'), since)) {
    final relative = p.relative(test, from: p.join(package, 'test'));
    if (!relative.endsWith('_test.dart')) {
      return null;
    }
    final name = '${relative.substring(0, relative.length - 10)}.dart';
    final covered = <String>[
      p.join(lib, name),
      p.join(lib, 'src', name),
    ].where((file) => File(file).existsSync());
    if (covered.isEmpty) {
      return null;
    }
    sources.addAll(covered);
  }
  return sources.toList();
}

/// The files under [directory] changed since [since]; deleted ones too,
/// unless [deleted] is false.
Future<List<String>> _changed(
  String directory,
  String since, {
  bool deleted = true,
}) async {
  final diff = await Process.run('git', <String>[
    'diff',
    '--name-only',
    if (!deleted) '--diff-filter=d',
    '$since...HEAD',
    '--',
    directory,
  ]);
  if (diff.exitCode != 0) {
    throw ProcessException('git', ['diff'], '${diff.stderr}', diff.exitCode);
  }
  return [
    for (final file in (diff.stdout as String).split('\n'))
      if (file.isNotEmpty) file,
  ];
}

/// Generated code (`*.g.dart`) is left alone: nobody wrote it, so a mutant
/// there says nothing about the tests.
final _handWritten = RegExp(r'(?<!\.g)\.dart$');

Future<void> _copyWorkspace(String from, String to) async {
  // Generated code is ignored by git but needed to build: bring it along.
  const copyTracked =
      '{ git ls-files -z --cached --others --exclude-standard; '
      "git ls-files -z --others --ignored --exclude-standard -- '*.g.dart'; } "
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

Future<void> _run(
  String root,
  String sandbox,
  List<_Scope> scopes,
  String? since,
) async {
  var failed = false;
  for (final scope in scopes) {
    if (scope.sources.isEmpty) {
      stdout.writeln('No source changed in ${scope.path} since $since.');
      continue;
    }
    failed = !await _mutate(root, sandbox, scope) || failed;
  }

  if (failed) {
    stderr.writeln('Mutation gate failed. Reports are under $_reportRoot/.');
    exitCode = 1;
  }
}

Future<bool> _mutate(String root, String sandbox, _Scope scope) async {
  final reportDir = p.join(root, _reportRoot, scope.package);
  final config = File(p.join(root, _reportRoot, '${scope.package}.xml'))
    ..createSync(recursive: true)
    ..writeAsStringSync(_configFor(scope));

  stdout.writeln('Mutating ${scope.path} (minimum MSI ${scope.minMsi}%)...');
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

String _configFor(_Scope scope) =>
    '''
<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
${scope.whole ? _directory(scope.sources.single) : _files(scope.sources)}
  <commands>
    <command group="test" expected-return="0" working-directory="${scope.path}" timeout="600">${scope.command}</command>
  </commands>
  <threshold failure="${scope.minMsi}">
    <rating over="99" name="A"/>
    <rating over="0" name="F"/>
  </threshold>
</mutations>
''';

String _directory(String lib) =>
    '''
  <directories>
    <directory recursive="true">$lib
      <matching pattern="${_handWritten.pattern}"/>
    </directory>
  </directories>''';

String _files(List<String> files) =>
    '''
  <files>
${[for (final file in files) '    <file>$file</file>'].join('\n')}
  </files>''';
