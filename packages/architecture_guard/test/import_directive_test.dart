import 'package:architecture_guard/architecture_guard.dart';
import 'package:test/test.dart';

void main() {
  group('ImportDirective', () {
    test('extracts the uri of an import line', () {
      expect(
        ImportDirective.parse("import 'package:flutter/material.dart';"),
        equals('package:flutter/material.dart'),
      );
    });

    test('extracts the uri of an export line', () {
      expect(
        ImportDirective.parse("export 'src/thing.dart';"),
        equals('src/thing.dart'),
      );
    });

    test('ignores an import that is commented out', () {
      expect(
        ImportDirective.parse("// import 'package:flutter/material.dart';"),
        isNull,
      );
    });
  });
}
