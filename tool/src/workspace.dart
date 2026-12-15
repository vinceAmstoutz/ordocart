/// Reading the pub workspace membership from the root pubspec.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'glob_match.dart';

/// One member package of the workspace.
class WorkspacePackage {
  /// Creates a workspace member.
  const new({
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
  final rootPubspec = loadYaml(
    File(p.join(rootPath, 'pubspec.yaml')).readAsStringSync(),
  ) as YamlMap;

  final members = rootPubspec['workspace'] as YamlList;

  return members.map((entry) {
    final relative = entry! as String;
    final absolute = p.join(rootPath, relative);
    final pubspec = loadYaml(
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
int countDartSources(String packagePath, List<String> excluded) =>
    dartSources(packagePath, excluded).length;

/// The Dart files under [packagePath]/lib that are not [excluded].
List<File> dartSources(String packagePath, List<String> excluded) {
  final lib = Directory(p.join(packagePath, 'lib'));
  if (!lib.existsSync()) {
    return const <File>[];
  }

  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .where(
        (file) =>
            !matchesAnyGlob(p.posix.joinAll(p.split(file.path)), excluded),
      )
      .toList();
}

/// Whether [source] holds code that runs: a function or method body.
///
/// Barrels and abstract ports declare without executing, so the coverage
/// trace legitimately leaves them out.
bool hasExecutableCode(String source) {
  final code = source
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp('//.*'), '');
  return RegExp(r'\)\s*(async\*?\s*|sync\*\s*)?(\{|=>)').hasMatch(code);
}
