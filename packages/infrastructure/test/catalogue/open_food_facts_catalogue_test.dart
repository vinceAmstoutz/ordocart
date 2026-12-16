import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

/// Products a shopper typically says, in every language of the app, and the
/// usual aisle each belongs to.
const Map<SeededSection, Map<String, List<String>>> _typical = {
  SeededSection.produce: {
    'en': ['apples', 'bananas', 'tomatoes', 'carrots', 'potatoes', 'lettuce'],
    'fr': ['pommes', 'bananes', 'tomates', 'carottes', 'poireaux', 'légumes'],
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
    'fr': ['glace', 'surgelés'],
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
    'en': ['laundry detergent', 'dishwashing liquid'],
    'fr': ['lessive', 'liquide vaisselle'],
    'es': ['detergente'],
    'de': ['Waschmittel', 'Spülmittel'],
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

  test('files a brand under the aisle of what it sells', () {
    expect(
      catalogue.aisleOf(ItemLabel('oreo'), SpokenLanguage.french),
      SeededSection.dryGoods,
    );
  });
}
