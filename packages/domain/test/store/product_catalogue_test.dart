import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('ProductCatalogue', () {
    test('knows which usual aisle a common product is in', () {
      expect(
        const ProductCatalogue().aisleOf(ItemLabel('œufs')),
        SeededSection.dairy,
      );
    });

    test('ignores the case the product was written in', () {
      expect(
        const ProductCatalogue().aisleOf(ItemLabel('Œufs')),
        SeededSection.dairy,
      );
    });

    test('recognises a product named with more words', () {
      expect(
        const ProductCatalogue().aisleOf(ItemLabel('œufs bio')),
        SeededSection.dairy,
      );
    });

    test('knows products in every language of the app', () {
      expect(
        <String>['eggs', 'huevos', 'Eier'].map(
          (product) => const ProductCatalogue().aisleOf(ItemLabel(product)),
        ),
        everyElement(SeededSection.dairy),
      );
    });
  });
}
