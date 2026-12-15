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
''';

void main() {
  group('Ruleset', () {
    test('resolves the layer a file belongs to from its path', () {
      final ruleset = Ruleset.fromYaml(_rules);

      expect(
        ruleset.layerOf('packages/application/lib/src/thing.dart')?.name,
        equals('application'),
      );
    });
  });
}
