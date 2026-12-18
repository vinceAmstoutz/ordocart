import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/src/catalogue/open_food_facts_aisles.g.dart';

/// What a shopper says, and the lines it must give, in every language.
const Map<SpokenLanguage, Map<String, List<String>>> _said = {
  SpokenLanguage.french: {
    'lait pain œufs': ['lait', 'pain', 'œufs'],
    'lait des œufs la farine': ['lait', 'œufs', 'farine'],
    '2 lait des œufs': ['lait', 'œufs'],
    'Du lait des oeufs': ['lait', 'oeufs'],
    'Du laits des oeufs': ['lait', 'oeufs'],
    'côte de porc viande hachée': ['côte de porc', 'viande hachée'],
    'sauce à la tomate': ['sauce à la tomate'],
    'Du rhum du lait des œufs de la farine et de la viande hachée': [
      'rhum',
      'lait',
      'œufs',
      'farine',
      'viande hachée',
    ],
    'sauce tomate': ['sauce tomate'],
    'pommes de terre': ['pommes de terre'],
    'café au lait': ['café au lait'],
    "jus d'orange": ["jus d'orange"],
    'yaourt nature beurre': ['yaourt nature', 'beurre'],
  },
  SpokenLanguage.english: {
    'milk bread eggs': ['milk', 'bread', 'eggs'],
    'peanut butter': ['peanut butter'],
    'chocolate milk': ['chocolate milk'],
    'olive oil bread': ['olive oil', 'bread'],
  },
  SpokenLanguage.spanish: {
    'leche pan huevos': ['leche', 'pan', 'huevos'],
    'salsa de tomate': ['salsa de tomate'],
    'aceite de oliva': ['aceite de oliva'],
  },
  SpokenLanguage.german: {
    'Milch Brot Eier': ['Milch', 'Brot', 'Eier'],
    'Olivenöl Butter': ['Olivenöl', 'Butter'],
  },
};

void main() {
  const parser = UtteranceParser(
    catalogue: ProductCatalogue(openFoodFactsAisles),
  );

  for (final MapEntry(key: language, value: phrases) in _said.entries) {
    for (final MapEntry(key: text, value: lines) in phrases.entries) {
      test('"$text" (${language.name}) gives $lines', () {
        expect([
          for (final item in parser.parse(
            Utterance(text: text, language: language),
          ))
            item.label.value,
        ], lines);
      });
    }
  }
}
