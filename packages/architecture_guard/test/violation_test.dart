import 'package:architecture_guard/architecture_guard.dart';
import 'package:test/test.dart';

Violation _at(int line) =>
    Violation(path: 'a.dart', line: line, message: 'rule');

void main() {
  group('Violation', () {
    test('hashes alike when equal, so duplicates collapse', () {
      expect(<Violation>{_at(1), _at(1)}, hasLength(1));
    });
  });
}
