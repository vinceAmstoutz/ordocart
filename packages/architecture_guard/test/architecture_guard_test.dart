import 'package:architecture_guard/architecture_guard.dart';
import 'package:test/test.dart';

const _rules = '''
layers:
  - name: domain
    package: domain
    path: packages/domain
    mayDependOn: []
forbiddenImports:
  domain:
    - "package:flutter/"
''';

void main() {
  late ArchitectureGuard guard;

  setUp(() {
    guard = ArchitectureGuard(Ruleset.fromYaml(_rules));
  });

  group('ArchitectureGuard', () {
    test('reports an import the layer forbids', () {
      const source = SourceFile(
        path: 'packages/domain/lib/src/thing.dart',
        content: "/// Doc.\nimport 'package:flutter/material.dart';\n",
      );

      expect(
        guard.inspect(source),
        equals(<Violation>[
          const Violation(
            path: 'packages/domain/lib/src/thing.dart',
            line: 2,
            message: 'domain must not import package:flutter/material.dart',
          ),
        ]),
      );
    });

    test('accepts an import the layer does not forbid', () {
      const source = SourceFile(
        path: 'packages/domain/lib/src/thing.dart',
        content: "import 'package:meta/meta.dart';\n",
      );

      expect(guard.inspect(source), isEmpty);
    });
  });
}
