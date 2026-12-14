import 'package:architecture_guard/architecture_guard.dart';
import 'package:test/test.dart';

const _rules = '''
layers:
  - name: domain
    package: domain
    path: packages/domain
    mayDependOn: []
  - name: application
    package: application
    path: packages/application
    mayDependOn: [domain]
forbiddenImports:
  domain:
    - "package:flutter/"
symbolBoundaries:
  - symbol: getIt
    allowedPaths:
      - packages/application/lib/injection.dart
excludedPatterns:
  - "**/*.g.dart"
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

    test('reports a dependency on a layer it may not depend on', () {
      const manifest = SourceFile(
        path: 'packages/domain/pubspec.yaml',
        content: 'name: domain\ndependencies:\n  application: ^0.1.0\n',
      );

      expect(
        guard.inspectManifest(manifest),
        equals(<Violation>[
          const Violation(
            path: 'packages/domain/pubspec.yaml',
            line: 3,
            message: 'domain must not depend on application',
          ),
        ]),
      );
    });

    test('reports a restricted symbol used outside its allowed paths', () {
      const source = SourceFile(
        path: 'packages/domain/lib/src/thing.dart',
        content: 'Object probe() => getIt<Object>();\n',
      );

      expect(
        guard.inspect(source),
        equals(<Violation>[
          const Violation(
            path: 'packages/domain/lib/src/thing.dart',
            line: 1,
            message:
                'getIt is only allowed in '
                'packages/application/lib/injection.dart',
          ),
        ]),
      );
    });

    test('accepts a restricted symbol inside its allowed paths', () {
      const source = SourceFile(
        path: 'packages/application/lib/injection.dart',
        content: 'Object probe() => getIt<Object>();\n',
      );

      expect(guard.inspect(source), isEmpty);
    });

    test('skips a file matching an excluded pattern', () {
      const source = SourceFile(
        path: 'packages/domain/lib/src/thing.g.dart',
        content: "import 'package:flutter/material.dart';\n",
      );

      expect(guard.inspect(source), isEmpty);
    });
  });
}
