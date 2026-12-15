import 'package:domain/domain.dart';
import 'package:test/test.dart';

class _Thing;

void main() {
  group('Id', () {
    test('rejects a blank value', () {
      expect(() => Id<_Thing>('  '), throwsA(isA<BlankIdentifier>()));
    });

    test('equals another identifier of the same type and value', () {
      expect(Id<_Thing>('a'), equals(Id<_Thing>('a')));
    });

    test('differs from another value', () {
      expect(Id<_Thing>('a'), isNot(equals(Id<_Thing>('b'))));
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<Id<_Thing>>{Id<_Thing>('a'), Id<_Thing>('a')}, hasLength(1));
    });
  });
}
