import 'package:domain/domain.dart';
import 'package:test/test.dart';

class _Thing {}

void main() {
  group('Id', () {
    test('rejects a blank value', () {
      expect(() => Id<_Thing>('  '), throwsA(isA<BlankIdentifier>()));
    });
  });
}
