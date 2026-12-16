import 'package:domain/domain.dart';
import 'package:test/test.dart';

const ProductCatalogue _catalogue = ProductCatalogue(<String, SeededSection>{
  'œufs': SeededSection.dairy,
  'eggs': SeededSection.dairy,
  'huevos': SeededSection.dairy,
  'eier': SeededSection.dairy,
  'orange': SeededSection.produce,
  'orange juice': SeededSection.drinks,
  'breads': SeededSection.bakery,
});

void main() {
  group('ProductCatalogue', () {
    test('knows which usual aisle a common product is in', () {
      expect(_catalogue.aisleOf(ItemLabel('œufs')), SeededSection.dairy);
    });

    test('ignores the case the product was written in', () {
      expect(_catalogue.aisleOf(ItemLabel('Œufs')), SeededSection.dairy);
    });

    test('recognises a product named with more words', () {
      expect(_catalogue.aisleOf(ItemLabel('œufs bio')), SeededSection.dairy);
    });

    test('knows products in every language of the app', () {
      expect(
        <String>[
          'eggs',
          'huevos',
          'Eier',
        ].map((product) => _catalogue.aisleOf(ItemLabel(product))),
        everyElement(SeededSection.dairy),
      );
    });

    test('prefers the longest name it knows', () {
      expect(
        _catalogue.aisleOf(ItemLabel('fresh orange juice')),
        SeededSection.drinks,
      );
    });

    test('recognises a product said in the singular', () {
      expect(_catalogue.aisleOf(ItemLabel('bread')), SeededSection.bakery);
    });
  });
}
