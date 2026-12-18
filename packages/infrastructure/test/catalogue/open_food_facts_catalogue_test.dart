import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

/// Products a shopper typically says, in every language of the app, and the
/// usual aisle each belongs to.
const Map<SeededSection, Map<String, List<String>>> _typical = {
  SeededSection.produce: {
    'en': ['apples', 'bananas', 'tomatoes', 'carrots', 'potatoes', 'lettuce'],
    'fr': [
      'pommes',
      'bananes',
      'tomates',
      'carottes',
      'poireaux',
      'légumes',
      'persil',
      'champignons',
    ],
    'es': ['manzanas', 'plátanos', 'tomates', 'zanahorias', 'patatas'],
    'de': ['Äpfel', 'Bananen', 'Tomaten', 'Karotten', 'Kartoffeln'],
  },
  SeededSection.bakery: {
    'en': ['bread', 'croissants', 'baguette'],
    'fr': ['pain', 'croissants', 'baguette', 'brioche'],
    'es': ['pan', 'croissants'],
    'de': ['Brot', 'Brötchen', 'Croissants'],
  },
  SeededSection.butcher: {
    'en': ['chicken', 'ham', 'sausages', 'beef'],
    'fr': ['poulet', 'jambon', 'saucisses', 'steak haché'],
    'es': ['pollo', 'jamón', 'salchichas'],
    'de': ['Hähnchen', 'Schinken', 'Würstchen'],
  },
  SeededSection.fishmonger: {
    'en': ['salmon', 'tuna', 'shrimps'],
    'fr': ['saumon', 'cabillaud', 'crevettes'],
    'es': ['salmón', 'merluza', 'gambas'],
    'de': ['Lachs', 'Garnelen'],
  },
  SeededSection.dairy: {
    'en': ['eggs', 'milk', 'butter', 'cheese', 'yogurts'],
    'fr': ['œufs', 'lait', 'beurre', 'gruyère', 'yaourts', 'pâte feuilletée'],
    'es': ['huevos', 'leche', 'mantequilla', 'queso', 'yogures'],
    'de': ['Eier', 'Milch', 'Butter', 'Käse', 'Joghurt'],
  },
  SeededSection.frozen: {
    'en': ['ice cream', 'frozen pizza'],
    'fr': ['glace', 'surgelés', 'champignons surgelés'],
    'es': ['helado'],
    'de': ['Eiscreme'],
  },
  SeededSection.dryGoods: {
    'en': ['pasta', 'rice', 'flour', 'sugar', 'coffee', 'jam'],
    'fr': ['pâtes', 'riz', 'farine', 'sucre', 'café', 'confiture'],
    'es': ['pasta', 'arroz', 'harina', 'azúcar', 'café'],
    'de': ['Nudeln', 'Reis', 'Mehl', 'Zucker', 'Kaffee'],
  },
  SeededSection.drinks: {
    'en': ['water', 'beer', 'wine', 'orange juice'],
    'fr': ['eau', 'bière', 'vin', "jus d'orange"],
    'es': ['agua', 'cerveza', 'vino', 'zumo de naranja'],
    'de': ['Wasser', 'Bier', 'Wein', 'Orangensaft'],
  },
  SeededSection.household: {
    'en': [
      'laundry detergent',
      'dishwashing liquid',
      'washing up liquid',
      'dish soap',
      'dishwasher tablets',
      'bin bags',
      'trash bags',
      'kitchen roll',
      'paper towels',
      'toilet paper',
      'aluminium foil',
      'cling film',
      'baking paper',
      'sponges',
      'bleach',
      'fabric softener',
      'cleaner',
      'air freshener',
      'rubber gloves',
      'disinfectant',
      'batteries',
      'light bulbs',
    ],
    'fr': [
      'lessive',
      'liquide vaisselle',
      'éponge vaisselle',
      'liquide lave-vaisselle',
      'sel lave-vaisselle',
      'sacs poubelle',
      'essuie-tout',
      'papier toilette',
      'papier aluminium',
      'film alimentaire',
      'papier cuisson',
      'nettoyant sol',
      'adoucissant',
      'désodorisant',
      'gants ménage',
      'javel',
      'détachant',
      'serpillière',
      'dégraissant',
      'anticalcaire',
      'désinfectant',
      'produit vitres',
      'balai',
      'chiffon',
      'insecticide',
      'allumettes',
      'piles',
      'ampoule',
      'bougies',
    ],
    'es': ['detergente'],
    'de': ['Waschmittel', 'Spülmittel', 'Persil'],
  },
  SeededSection.hygiene: {
    'en': ['shampoo', 'toothpaste', 'deodorant'],
    'fr': ['shampoing', 'dentifrice', 'déodorant'],
    'es': ['champú', 'desodorante'],
    'de': ['Shampoo', 'Zahnpasta', 'Deodorant'],
  },
  SeededSection.pets: {
    'en': ['dog food', 'cat food'],
    'fr': ['croquettes', 'pâtée pour chat'],
    'es': ['comida para perros'],
    'de': ['Hundefutter', 'Katzenfutter'],
  },
};

const Map<String, SpokenLanguage> _languages = {
  'en': SpokenLanguage.english,
  'fr': SpokenLanguage.french,
  'es': SpokenLanguage.spanish,
  'de': SpokenLanguage.german,
};

/// Brands shoppers say instead of the product, the same in every language.
const Map<SeededSection, List<String>> _brands = {
  SeededSection.bakery: ['Harrys', 'Pasquier', 'Jacquet'],
  SeededSection.butcher: ['Herta', 'Fleury Michon'],
  SeededSection.dairy: [
    'Danone',
    'Activia',
    'Yoplait',
    'Babybel',
    'Actimel',
    'Kiri',
    'Président',
    'Lactel',
    'Alpro',
    'Boursin',
  ],
  SeededSection.frozen: ['Magnum', 'Häagen-Dazs', 'Findus', 'Iglo'],
  SeededSection.dryGoods: [
    'Oreo',
    'Kinder Bueno',
    'Nutella',
    'Barilla',
    'Panzani',
    'Pringles',
    'Milka',
    'Haribo',
    'Nescafé',
    'Lavazza',
    'Twix',
    'Snickers',
    'KitKat',
    'Heinz',
    'Amora',
    'Knorr',
    'Maggi',
    'Bonne Maman',
  ],
  SeededSection.drinks: [
    'Coca-Cola',
    'Coca',
    'Coca Cola',
    'Pepsi',
    'Fanta',
    'Sprite',
    'Orangina',
    'Schweppes',
    'Evian',
    'Perrier',
    'Vittel',
    'Volvic',
    'Cristaline',
    'Red Bull',
    'Heineken',
    'Kronenbourg',
    'Tropicana',
  ],
  SeededSection.household: [
    'Ariel',
    'Fairy',
    'Finish',
    'Sopalin',
    'Lenor',
    'Vanish',
    'Ajax',
    'Domestos',
    'Cif',
  ],
  SeededSection.hygiene: [
    'Colgate',
    'Elmex',
    'Nivea',
    'Dove',
    'Gillette',
    'Pampers',
    'Huggies',
    'Sanex',
    'Kleenex',
    'Tempo',
  ],
  SeededSection.pets: [
    'Whiskas',
    'Felix',
    'Pedigree',
    'Sheba',
    'Purina',
    'Friskies',
  ],
};

void main() {
  const catalogue = ProductCatalogue(openFoodFactsAisles);

  for (final MapEntry(key: aisle, value: byLanguage) in _typical.entries) {
    for (final MapEntry(key: language, value: products) in byLanguage.entries) {
      for (final product in products) {
        test('files "$product" ($language) under ${aisle.name}', () {
          expect(
            catalogue.aisleOf(ItemLabel(product), _languages[language]!),
            aisle,
          );
        });
      }
    }
  }

  test('does not read an English word as its Spanish namesake', () {
    expect(
      catalogue.aisleOf(ItemLabel('frying pan'), SpokenLanguage.english),
      isNull,
    );
  });

  for (final MapEntry(key: aisle, value: brands) in _brands.entries) {
    for (final brand in brands) {
      for (final language in SpokenLanguage.values) {
        test('files the brand "$brand" (${language.name}) under '
            '${aisle.name}', () {
          expect(catalogue.aisleOf(ItemLabel(brand), language), aisle);
        });
      }
    }
  }
}
