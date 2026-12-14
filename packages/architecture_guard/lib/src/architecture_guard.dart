import 'package:architecture_guard/src/import_directive.dart';
import 'package:architecture_guard/src/layer.dart';
import 'package:architecture_guard/src/ruleset.dart';
import 'package:architecture_guard/src/source_file.dart';
import 'package:architecture_guard/src/violation.dart';
import 'package:yaml/yaml.dart';

/// Checks source files against a [Ruleset].
final class ArchitectureGuard {
  /// Creates a guard enforcing [_ruleset].
  const new(this._ruleset);

  final Ruleset _ruleset;

  /// Every breach of the ruleset found in [source].
  List<Violation> inspect(SourceFile source) {
    final layer = _ruleset.layerOf(source.path);
    final forbidden = _ruleset.forbiddenImportsFor(source.path);
    final lines = source.content.split('\n');
    final violations = <Violation>[];
    for (var index = 0; index < lines.length; index++) {
      final uri = ImportDirective.parse(lines[index]);
      if (uri != null && forbidden.any(uri.startsWith)) {
        violations.add(
          Violation(
            path: source.path,
            line: index + 1,
            message: '${layer?.name} must not import $uri',
          ),
        );
      }
    }
    return violations;
  }

  /// Every dependency the pubspec [manifest] declares on a layer it may not
  /// depend on.
  List<Violation> inspectManifest(SourceFile manifest) {
    final layer = _ruleset.layerOf(manifest.path);
    final document = loadYamlNode(manifest.content) as YamlMap;
    return <Violation>[
      for (final section in const <String>['dependencies', 'dev_dependencies'])
        for (final dependency
            in ((document.nodes[section] as YamlMap?)?.nodes.keys ??
                    const <Object>[])
                .cast<YamlScalar>())
          if (_isForbiddenEdge(layer, dependency.value as String))
            Violation(
              path: manifest.path,
              line: dependency.span.start.line + 1,
              message: '${layer?.name} must not depend on ${dependency.value}',
            ),
    ];
  }

  bool _isForbiddenEdge(Layer? from, String package) {
    final to = _ruleset.layerOfPackage(package);
    return from != null && to != null && !from.mayDependOnLayer(to);
  }
}
