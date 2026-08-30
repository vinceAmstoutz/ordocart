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

    test('collapses runs of whitespace inside the label', () {
      expect(ItemLabel('olive   oil').value, 'olive oil');
    });

    test('equals another label that normalises to the same text', () {
      expect(ItemLabel(' milk '), equals(ItemLabel('milk')));
    });

    test('differs from a label with different text', () {
      expect(ItemLabel('milk'), isNot(equals(ItemLabel('bread'))));
    });
  });
}
