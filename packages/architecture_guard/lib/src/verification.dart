import 'dart:io';

import 'package:architecture_guard/src/architecture_guard.dart';
import 'package:architecture_guard/src/layer.dart';
import 'package:architecture_guard/src/ruleset.dart';
import 'package:architecture_guard/src/source_file.dart';
import 'package:architecture_guard/src/violation.dart';
import 'package:path/path.dart' as p;

/// Runs the guard over every layer of the workspace at a root directory.
final class Verification {
  /// Verifies the workspace at [_root], writing findings to [_report].
  const new(this._root, this._report);

  final String _root;
  final StringSink _report;

  /// Checks the whole workspace and returns the process exit code: zero when
  /// the ruleset holds, non-zero when anything breaks it.
  int run() {
    final ruleset = Ruleset.fromYaml(_read('architecture.yaml'));
    final guard = ArchitectureGuard(ruleset);
    final violations = <Violation>[
      for (final layer in ruleset.layers) ...[
        ...guard.inspectManifest(_source('${layer.path}/pubspec.yaml')),
        for (final path in _dartFilesOf(layer)) ...guard.inspect(_source(path)),
      ],
    ];
    _report.writeAll(violations.map((violation) => '$violation\n'));
    return violations.isEmpty ? 0 : 1;
  }

  Iterable<String> _dartFilesOf(Layer layer) =>
      Directory(p.join(_root, layer.path))
          .listSync(recursive: true)
          .whereType<File>()
          .map(
            (file) =>
                p.posix.joinAll(p.split(p.relative(file.path, from: _root))),
          )
          .where((path) => path.endsWith('.dart'))
          .where((path) => !path.split('/').any(_isHidden));

  static bool _isHidden(String segment) => segment.startsWith('.');

  SourceFile _source(String relativePath) =>
      SourceFile(path: relativePath, content: _read(relativePath));

  String _read(String relativePath) =>
      File(p.join(_root, relativePath)).readAsStringSync();
}
