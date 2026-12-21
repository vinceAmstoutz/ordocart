// Fails when a direct or dev dependency is behind a release it could use.
//
// "Use the latest versions" is a requirement that decays the moment it is
// written down, so it is expressed as a gate rather than a sentence in a
// README. Dependabot opens the pull requests; this makes ignoring them visible.
//
// Direct and dev dependencies are considered: a stale test runner or code
// generator is as much a choice of this repository as a stale library.
// Transitive ones are the concern of the packages that chose them, and gating
// on those would block the build on somebody else's release cadence. For the
// same reason the bar is the newest release the workspace can resolve: one
// held back by the Flutter SDK or another package is named, not failed.
//
// A release counts only once it has been out for the cooldown Dependabot
// waits too (tool/src/freshness.dart), so the gate never asks for a release
// no pull request proposes yet.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/freshness.dart';
import 'src/workspace.dart';

/// Dependencies allowed to lag, each with the reason and a tracking issue.
/// Entries without a reason are rejected: an unexplained exception is how a
/// gate rots into decoration.
const Map<String, String> _allowedToLag = <String, String>{};

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final packages = readWorkspacePackages(root);

  var stale = false;

  for (final package in packages) {
    final result = await Process.run('dart', <String>[
      'pub',
      'outdated',
      '--json',
    ], workingDirectory: package.path);

    if (result.exitCode != 0) {
      stderr
        ..writeln('dart pub outdated failed in ${package.relativePath}:')
        ..writeln(result.stderr);
      exitCode = 1;
      return;
    }

    final report = jsonDecode(result.stdout as String) as Map<String, dynamic>;
    final dependencies = (report['packages'] as List<dynamic>?) ?? <dynamic>[];

    for (final dynamic entry in dependencies) {
      final dependency = entry as Map<String, dynamic>;
      final name = dependency['package'] as String;

      // Transitive versions are chosen by the packages that pull them in.
      if (dependency['kind'] != 'direct' && dependency['kind'] != 'dev') {
        continue;
      }

      // Workspace-internal packages have no upstream to be behind.
      if (packages.any((other) => other.name == name)) {
        continue;
      }

      final current = _version(dependency['current']);
      final latest = _version(dependency['latest']);
      final target = _version(dependency['resolvable']) ?? latest;
      if (current == null || target == null || latest == null) {
        continue;
      }

      if (target != latest) {
        stdout.writeln(
          '  ~ ${package.relativePath}: $name $latest cannot be resolved '
          'with the rest of the workspace yet',
        );
      }
      if (current == target) {
        continue;
      }

      final due = dueUpgrade(
        current: current,
        target: target,
        published: await _publicationTimes(name),
        now: DateTime.now().toUtc(),
      );
      if (due == null) {
        stdout.writeln(
          '  ~ ${package.relativePath}: $name $target is less than '
          '${cooldown.inDays} days old, $current stays for now',
        );
        continue;
      }

      if (_allowedToLag.containsKey(name)) {
        stdout.writeln(
          '  ~ $name $current (latest $latest), '
          'pinned: ${_allowedToLag[name]}',
        );
        continue;
      }

      stdout.writeln(
        '  ! ${package.relativePath}: $name is at $current, '
        '$due has been out for ${cooldown.inDays} days',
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

  stdout.writeln(
    'Every direct and dev dependency is at its latest release, '
    'or the newer one is less than ${cooldown.inDays} days old.',
  );
}

/// When each version of the hosted package [name] was published, read from
/// the package repository pub itself uses.
Future<Map<String, DateTime>> _publicationTimes(String name) async {
  final host = Platform.environment['PUB_HOSTED_URL'] ?? 'https://pub.dev';
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse('$host/api/packages/${Uri.encodeComponent(name)}'),
    );
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.pub.v2+json',
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('$host answered ${response.statusCode} for $name');
    }
    final versions =
        (jsonDecode(body) as Map<String, dynamic>)['versions'] as List<dynamic>;
    return {
      for (final dynamic entry in versions)
        if (entry case {
          'version': final String version,
          'published': final String published,
        })
          version: DateTime.parse(published),
    };
  } finally {
    client.close();
  }
}

String? _version(Object? node) {
  if (node is Map<String, dynamic>) {
    return node['version'] as String?;
  }
  return null;
}
