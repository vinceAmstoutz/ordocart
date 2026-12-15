import 'dart:io';

import 'package:architecture_guard/architecture_guard.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _rules = '''
layers:
  - name: domain
    package: domain
    path: packages/domain
    mayDependOn: []
forbiddenImports:
  domain:
    - "dart:io"
''';

void main() {
  late Directory workspace;
  late StringBuffer report;

  setUp(() {
    workspace = Directory.systemTemp.createTempSync('guard_');
    report = StringBuffer();
    _write(workspace, 'architecture.yaml', _rules);
    _write(workspace, 'packages/domain/pubspec.yaml', 'name: domain\n');
  });

  tearDown(() => workspace.deleteSync(recursive: true));

  group('Verification', () {
    test('fails and names the breach when a layer breaks a rule', () {
      _write(workspace, 'packages/domain/lib/a.dart', "import 'dart:io';\n");

      final exitCode = Verification(workspace.path, report).run();

      expect(exitCode, isNot(0));
      expect(
        report.toString(),
        contains(
          'packages/domain/lib/a.dart:1  domain must not import dart:io',
        ),
      );
    });

    test('passes when every layer keeps to the ruleset', () {
      _write(workspace, 'packages/domain/lib/a.dart', "import 'dart:math';\n");

      expect(Verification(workspace.path, report).run(), equals(0));
    });

    test('ignores tool output inside hidden directories', () {
      _write(
        workspace,
        'packages/domain/.dart_tool/build/a.dart',
        "import 'dart:io';\n",
      );

      expect(Verification(workspace.path, report).run(), equals(0));
    });
  });
}

void _write(Directory root, String relativePath, String content) {
  File(p.join(root.path, relativePath))
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}
