import 'package:architecture_guard/src/import_directive.dart';
import 'package:architecture_guard/src/ruleset.dart';
import 'package:architecture_guard/src/source_file.dart';
import 'package:architecture_guard/src/violation.dart';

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
}
