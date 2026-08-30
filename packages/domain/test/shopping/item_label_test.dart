import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('ItemLabel', () {
    test('rejects a label that is only whitespace', () {
      expect(() => ItemLabel('   '), throwsA(isA<BlankItemLabel>()));
    });

    test('trims surrounding whitespace', () {
      expect(ItemLabel('  milk  ').value, 'milk');
    });
  });
}
