import 'package:domain/domain.dart';
import 'package:test/test.dart';

const ProductCatalogue _catalogue = ProductCatalogue(
  <SpokenLanguage, Map<String, SeededSection>>{
    SpokenLanguage.english: <String, SeededSection>{
      'eggs': SeededSection.dairy,
      'orange': SeededSection.produce,
      'orange juice': SeededSection.drinks,
      'breads': SeededSection.bakery,
    },
    SpokenLanguage.french: <String, SeededSection>{
      'œufs': SeededSection.dairy,
      'croissant': SeededSection.bakery,
      'champignons': SeededSection.produce,
      'sel': SeededSection.dryGoods,
      'tomate': SeededSection.produce,
      'poire': SeededSection.produce,
      'pommes': SeededSection.produce,
      'pommes de terre': SeededSection.produce,
    },
    SpokenLanguage.spanish: <String, SeededSection>{
      'huevos': SeededSection.dairy,
      'pan': SeededSection.bakery,
    },
    SpokenLanguage.german: <String, SeededSection>{
      'eier': SeededSection.dairy,
      'leinen': SeededSection.pets,
    },
  },
);

SeededSection? _aisleOf(String product, [SpokenLanguage? language]) =>
    _catalogue.aisleOf(ItemLabel(product), language ?? SpokenLanguage.english);

void main() {
  group('ProductCatalogue', () {
    test('knows which usual aisle a common product is in', () {
      expect(_aisleOf('œufs', SpokenLanguage.french), SeededSection.dairy);
    });

    test('ignores the case the product was written in', () {
      expect(_aisleOf('Œufs', SpokenLanguage.french), SeededSection.dairy);
    });

    test('recognises a product named with more words', () {
      expect(_aisleOf('œufs bio', SpokenLanguage.french), SeededSection.dairy);
    });

    test('knows products in every language of the app', () {
      expect(
        <(String, SpokenLanguage)>[
          ('eggs', SpokenLanguage.english),
          ('huevos', SpokenLanguage.spanish),
          ('Eier', SpokenLanguage.german),
        ].map((said) => _aisleOf(said.$1, said.$2)),
        everyElement(SeededSection.dairy),
      );
    });

    test('prefers the longest name it knows', () {
      expect(_aisleOf('fresh orange juice'), SeededSection.drinks);
    });

    test('recognises a product said in the singular', () {
      expect(_aisleOf('bread'), SeededSection.bakery);
    });

    test('looks a product up in the language it was said in', () {
      expect(_aisleOf('frying pan'), isNull);
    });

    test('recognises a product of several words said in the singular', () {
      expect(
        _aisleOf('pomme de terre', SpokenLanguage.french),
        SeededSection.produce,
      );
    });

    test('recognises a product written with a letter missing', () {
      expect(
        _aisleOf('champigons', SpokenLanguage.french),
        SeededSection.produce,
      );
    });

    test('takes no short word for a product missing a letter', () {
      expect(_aisleOf('se', SpokenLanguage.french), isNull);
    });

    test('reads a word of five letters as a product missing one', () {
      expect(_aisleOf('tomte', SpokenLanguage.french), SeededSection.produce);
    });

    test('takes no word of four letters for a product missing one', () {
      expect(_aisleOf('pore', SpokenLanguage.french), isNull);
    });

    test('takes no word of four letters for a plural missing one', () {
      expect(_aisleOf('pome', SpokenLanguage.french), isNull);
    });

    test('takes no word missing its first letter for a product', () {
      expect(_aisleOf('einen', SpokenLanguage.german), isNull);
    });

    test('recognises a product said in the plural', () {
      expect(
        _aisleOf('croissants', SpokenLanguage.french),
        SeededSection.bakery,
      );
    });
  });
}
