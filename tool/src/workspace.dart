/// Reading the pub workspace membership from the root pubspec.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'glob_match.dart';

/// One member package of the workspace.
class WorkspacePackage {
  /// Creates a workspace member.
  const WorkspacePackage({
    required this.name,
    required this.path,
    required this.relativePath,
  });

  /// The package name declared in its pubspec.
  final String name;

  /// Absolute path to the package directory.
  final String path;

  /// Path relative to the workspace root, using forward slashes.
  final String relativePath;
}

/// Reads every member declared under `workspace:` in the root pubspec.
List<WorkspacePackage> readWorkspacePackages(String rootPath) {
  final YamlMap rootPubspec = loadYaml(
    File(p.join(rootPath, 'pubspec.yaml')).readAsStringSync(),
  ) as YamlMap;

  final YamlList members = rootPubspec['workspace'] as YamlList;

  return members.map((Object? entry) {
    final String relative = entry! as String;
    final String absolute = p.join(rootPath, relative);
    final YamlMap pubspec = loadYaml(
      File(p.join(absolute, 'pubspec.yaml')).readAsStringSync(),
    ) as YamlMap;

    return WorkspacePackage(
      name: pubspec['name'] as String,
      path: absolute,
      relativePath: p.posix.joinAll(p.split(relative)),
    );
  }).toList();
}

/// Counts the Dart source files under `lib/` in [packagePath], ignoring
/// anything matching [excluded].
int countDartSources(String packagePath, List<String> excluded) {
  final Directory lib = Directory(p.join(packagePath, 'lib'));
  if (!lib.existsSync()) {
    return 0;
  }

  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((File file) => file.path.endsWith('.dart'))
      .where(
        (File file) => !matchesAnyGlob(
          p.posix.joinAll(p.split(file.path)),
          excluded,
        ),
      )
      .length;
}
