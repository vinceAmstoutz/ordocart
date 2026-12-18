import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/src/catalogue/open_food_facts_aisles.g.dart';

/// What a shopper says, and the lines it must give, in every language.
const Map<SpokenLanguage, Map<String, List<String>>> _said = {
  SpokenLanguage.french: {
    'poulet rôti x2 et lardon x2': ['poulet rôti x2', 'lardon x2'],
    '2 poulets rôtis et 2 lardons': ['poulets rôtis', 'lardons'],
    'lait pain lardons tomates': ['lait', 'pain', 'lardons', 'tomates'],
    'il me faut de la crème fraîche et des lardons': [
      'crème fraîche',
      'lardons',
    ],
    'crème fraîche lardons gruyère râpé': [
      'crème fraîche',
      'lardons',
      'gruyère râpé',
    ],
    'pomme de terre oignon carotte': ['pomme de terre', 'oignon', 'carotte'],
    'oignons rouges ail échalotes': ['oignons rouges', 'ail', 'échalotes'],
    'gousses d\'ail persil basilic': ['gousses d\'ail', 'persil', 'basilic'],
    'sirop de menthe jus d\'orange': ['sirop de menthe', 'jus d\'orange'],
    'menthe fraîche et sirop de menthe': ['menthe fraîche', 'sirop de menthe'],
    'bouillon de poulet et bouillon de légumes': [
      'bouillon de poulet',
      'bouillon de légumes',
    ],
    'pizza surgelée et pâte à pizza': ['pizza surgelée', 'pâte à pizza'],
    'sauce pizza et mozzarella': ['sauce pizza', 'mozzarella'],
    'noix de cajou noix de coco': ['noix de cajou', 'noix de coco'],
    'chou fleur chou de bruxelles': ['chou fleur', 'chou de bruxelles'],
    'saucisson chorizo jambon de bayonne': [
      'saucisson',
      'chorizo',
      'jambon de bayonne',
    ],
    'crème fraîche crème solaire': ['crème fraîche', 'crème solaire'],
    'beurre de cacahuète beurre doux': ['beurre de cacahuète', 'beurre doux'],
    'mousse au chocolat et mousse à raser': [
      'mousse au chocolat',
      'mousse à raser',
    ],
    'canard wc et magret de canard': ['canard wc', 'magret de canard'],
    'capsules de café et capsules de lessive': [
      'capsules de café',
      'capsules de lessive',
    ],
    'brosse à dents dentifrice': ['brosse à dents', 'dentifrice'],
    'papier toilette pq essuie-tout': ['papier toilette', 'pq', 'essuie-tout'],
    'frites surgelées pommes noisettes': [
      'frites surgelées',
      'pommes noisettes',
    ],
    'thon en boîte et sardines en boîte': [
      'thon en boîte',
      'sardines en boîte',
    ],
    'pains à burger steaks hachés cheddar': [
      'pains à burger',
      'steaks hachés',
      'cheddar',
    ],
    'fraises tagada carambar': ['fraises tagada', 'carambar'],
    'lait demi écrémé oeufs bio beurre doux': [
      'lait demi écrémé',
      'oeufs bio',
      'beurre doux',
    ],
    'patate douce citron vert coriandre': [
      'patate douce',
      'citron vert',
      'coriandre',
    ],
    'litière croquettes pour chat': ['litière', 'croquettes pour chat'],
    'lait pain œufs': ['lait', 'pain', 'œufs'],
    'champignon banane': ['champignon', 'banane'],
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
    'il me faut du pain du beurre et de la confiture': [
      'pain',
      'beurre',
      'confiture',
    ],
    'des pommes des bananes et des oranges': ['pommes', 'bananes', 'oranges'],
    '2 kilos de pommes de terre et un poulet': ['pommes de terre', 'poulet'],
    'du jambon du fromage râpé et des pâtes': [
      'jambon',
      'fromage râpé',
      'pâtes',
    ],
    'du papier toilette et du liquide vaisselle': [
      'papier toilette',
      'liquide vaisselle',
    ],
    'un paquet de café et du sucre': ['café', 'sucre'],
    'rajoute des œufs du lait et de la crème fraîche': [
      'œufs',
      'lait',
      'crème fraîche',
    ],
    'du saumon des crevettes et du riz': ['saumon', 'crevettes', 'riz'],
    "j'ai besoin de lessive et d'éponges": ['lessive', 'éponges'],
    '500 g de beurre 2 litres de lait et des œufs': ['beurre', 'lait', 'œufs'],
    'du dentifrice du shampoing et du gel douche': [
      'dentifrice',
      'shampoing',
      'gel douche',
    ],
    'de la moutarde de la mayonnaise et du ketchup': [
      'moutarde',
      'mayonnaise',
      'ketchup',
    ],
    "de l'huile d'olive du sel et du poivre": [
      "huile d'olive",
      'sel',
      'poivre',
    ],
    "de l'eau gazeuse et du jus d'orange": ['eau gazeuse', "jus d'orange"],
    "des oignons de l'ail et du persil": ['oignons', 'ail', 'persil'],
    "un litre de lait et une douzaine d'œufs": ['lait', 'œufs'],
    'du coca de la bière et du vin blanc': ['coca', 'bière', 'vin blanc'],
    "ajoute du lait s'il te plaît": ['lait'],
    'des céréales du chocolat et de la farine': [
      'céréales',
      'chocolat',
      'farine',
    ],
    'des fraises de la salade et des concombres': [
      'fraises',
      'salade',
      'concombres',
    ],
    'du lait des eux et du pain': ['lait', 'œufs', 'pain'],
    'des yeux de la farine': ['œufs', 'farine'],
    'du beurre et puis des œufs': ['beurre', 'œufs'],
    'avec des oeufs et du sucre': ['oeufs', 'sucre'],
    'une bouteille de vin rouge et un pot de confiture': [
      'vin rouge',
      'confiture',
    ],
    'un sachet de gruyère râpé et deux boîtes de thon': [
      'gruyère râpé',
      'thon',
    ],
  },
  SpokenLanguage.english: {
    'milk bread eggs': ['milk', 'bread', 'eggs'],
    'peanut butter': ['peanut butter'],
    'chocolate milk': ['chocolate milk'],
    'olive oil bread': ['olive oil', 'bread'],
    'some apples bananas and a pineapple': ['apples', 'bananas', 'pineapple'],
    'I need butter cheese and some ham': ['butter', 'cheese', 'ham'],
    'can you add orange juice and some yogurt': ['orange juice', 'yogurt'],
    'pasta tomato sauce and parmesan': ['pasta', 'tomato sauce', 'parmesan'],
    'the milk the eggs and the flour': ['milk', 'eggs', 'flour'],
    'minced beef onions and garlic': ['minced beef', 'onions', 'garlic'],
    'two dozen eggs and some milk': ['eggs', 'milk'],
    "don't forget the bread": ['bread'],
    'a bottle of wine and a can of tuna': ['wine', 'tuna'],
  },
  SpokenLanguage.spanish: {
    'leche pan huevos': ['leche', 'pan', 'huevos'],
    'salsa de tomate': ['salsa de tomate'],
    'aceite de oliva': ['aceite de oliva'],
    'necesito leche huevos y harina': ['leche', 'huevos', 'harina'],
    'dos kilos de patatas y un pollo': ['patatas', 'pollo'],
    'el pan la leche y los huevos': ['pan', 'leche', 'huevos'],
    'añade yogur y zumo de naranja': ['yogur', 'zumo de naranja'],
    'unas manzanas plátanos y naranjas': ['manzanas', 'plátanos', 'naranjas'],
    'no olvides el pan': ['pan'],
    'un litro de leche y una docena de huevos': ['leche', 'huevos'],
    'una botella de vino y una lata de atún': ['vino', 'atún'],
  },
  SpokenLanguage.german: {
    'banane birne zitrone': ['banane', 'birne', 'zitrone'],
    'zwiebeln knoblauch ingwer': ['zwiebeln', 'knoblauch', 'ingwer'],
    'kartoffel karotte gurke': ['kartoffel', 'karotte', 'gurke'],
    'sahne saure sahne schmand': ['sahne', 'saure sahne', 'schmand'],
    'tomaten passierte tomaten zwiebeln': [
      'tomaten',
      'passierte tomaten',
      'zwiebeln',
    ],
    'wiener schnitzel pommes': ['wiener schnitzel', 'pommes'],
    'frankfurter würstchen brötchen senf': [
      'frankfurter würstchen',
      'brötchen',
      'senf',
    ],
    'speck eier toast': ['speck', 'eier', 'toast'],
    'hack zwiebeln tomatensoße': ['hack', 'zwiebeln', 'tomatensoße'],
    'pizza margherita pizza salami': ['pizza margherita', 'pizza salami'],
    'weißwurst brezn senf': ['weißwurst', 'brezn', 'senf'],
    'rote paprika gelbe paprika grüne paprika': [
      'rote paprika',
      'gelbe paprika',
      'grüne paprika',
    ],
    'spülmittel schwämme müllbeutel': ['spülmittel', 'schwämme', 'müllbeutel'],
    'toilettenpapier küchenrolle taschentücher': [
      'toilettenpapier',
      'küchenrolle',
      'taschentücher',
    ],
    'wc reiniger glasreiniger weichspüler': [
      'wc reiniger',
      'glasreiniger',
      'weichspüler',
    ],
    'alufolie frischhaltefolie backpapier': [
      'alufolie',
      'frischhaltefolie',
      'backpapier',
    ],
    'zahnbürste rasierer sonnencreme': [
      'zahnbürste',
      'rasierer',
      'sonnencreme',
    ],
    'tortilla chips salsa': ['tortilla chips', 'salsa'],
    'kokosmilch currypaste reis': ['kokosmilch', 'currypaste', 'reis'],
    'öl essig salz pfeffer': ['öl', 'essig', 'salz', 'pfeffer'],
    'weiße bohnen kidney bohnen mais': [
      'weiße bohnen',
      'kidney bohnen',
      'mais',
    ],
    'orangen saft apfel saft': ['orangen saft', 'apfel saft'],
    'toast brot hack fleisch': ['toast brot', 'hack fleisch'],
    'saure gurken senf ketchup': ['saure gurken', 'senf', 'ketchup'],
    'chicken nuggets pommes eis': ['chicken nuggets', 'pommes', 'eis'],
    'thüringer bratwurst rinderhack lardons': [
      'thüringer bratwurst',
      'rinderhack',
      'lardons',
    ],
    'rotwein saft limo': ['rotwein', 'saft', 'limo'],
    'katzenfutter leckerlis katzenstreu': [
      'katzenfutter',
      'leckerlis',
      'katzenstreu',
    ],
    'Milch Brot Eier': ['Milch', 'Brot', 'Eier'],
    'Olivenöl Butter': ['Olivenöl', 'Butter'],
    'ich brauche Milch Eier und Mehl': ['Milch', 'Eier', 'Mehl'],
    'zwei Kilo Kartoffeln und ein Hähnchen': ['Kartoffeln', 'Hähnchen'],
    'die Milch das Brot und die Eier': ['Milch', 'Brot', 'Eier'],
    'Milch die Eier das Mehl': ['Milch', 'Eier', 'Mehl'],
    'vergiss das Brot nicht': ['Brot'],
    'bitte Milch hinzufügen': ['Milch'],
    'ein Liter Milch und ein Dutzend Eier': ['Milch', 'Eier'],
    'eine Flasche Wein und ein Glas Honig': ['Wein', 'Honig'],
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
