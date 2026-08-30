// Fails when a direct dependency is behind its latest published release.
//
// "Use the latest versions" is a requirement that decays the moment it is
// written down, so it is expressed as a gate rather than a sentence in a
// README. Renovate opens the pull requests; this makes ignoring them visible.
//
// Only direct dependencies are considered. Transitive ones are the concern of
// the packages that chose them, and gating on those would block the build on
// somebody else's release cadence.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/workspace.dart';

/// Dependencies allowed to lag, each with the reason and a tracking issue.
/// Entries without a reason are rejected: an unexplained exception is how a
/// gate rots into decoration.
const Map<String, String> _allowedToLag = <String, String>{};

Future<void> main(List<String> args) async {
  final String root = Directory.current.path;
  final List<WorkspacePackage> packages = readWorkspacePackages(root);

  var stale = false;

  for (final WorkspacePackage package in packages) {
    final ProcessResult result = await Process.run(
      'dart',
      <String>['pub', 'outdated', '--json', '--no-dev-dependencies'],
      workingDirectory: package.path,
    );

    if (result.exitCode != 0) {
      stderr
        ..writeln('dart pub outdated failed in ${package.relativePath}:')
        ..writeln(result.stderr);
      exitCode = 1;
      return;
    }

    final Map<String, dynamic> report =
        jsonDecode(result.stdout as String) as Map<String, dynamic>;
    final List<dynamic> dependencies =
        (report['packages'] as List<dynamic>?) ?? <dynamic>[];

    for (final dynamic entry in dependencies) {
      final Map<String, dynamic> dependency = entry as Map<String, dynamic>;
      final String name = dependency['name'] as String;

      // Workspace-internal packages have no upstream to be behind.
      if (packages.any((WorkspacePackage other) => other.name == name)) {
        continue;
      }

      final String? current = _version(dependency['current']);
      final String? latest = _version(dependency['latest']);
      if (current == null || latest == null || current == latest) {
        continue;
      }

      if (_allowedToLag.containsKey(name)) {
        stdout.writeln(
          '  ~ $name $current (latest $latest) — pinned: ${_allowedToLag[name]}',
        );
        continue;
      }

      stdout.writeln(
        '  ! ${package.relativePath}: $name is at $current, latest is $latest',
      );
      stale = true;
    }
  }

  if (stale) {
    stderr.writeln(
      '\nDependency freshness gate failed. Upgrade, or add an entry to '
      '_allowedToLag in ${p.join('tool', 'check_dependency_freshness.dart')} '
      'with the reason and a tracking issue.',
    );
    exitCode = 1;
    return;
  }

  stdout.writeln('Every direct dependency is at its latest release.');
}

String? _version(Object? node) {
  if (node is Map<String, dynamic>) {
    return node['version'] as String?;
  }
  return null;
}
