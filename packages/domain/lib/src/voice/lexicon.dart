import 'package:domain/src/shopping/quantity.dart';
import 'package:domain/src/voice/spoken_language.dart';
import 'package:meta/meta.dart';

/// The words one language uses when a shopping list is dictated.
///
/// Held as data per language rather than as branching code, so adding a
/// language is a table entry and the parsing rules stay one implementation.
@immutable
class Lexicon {
  /// Creates a lexicon.
  const new({
    required this.conjunctions,
    required this.requestWords,
    required this.articles,
    required this.fillers,
    required this.numbers,
    required this.units,
    this.singularArticles = const <String>{},
    this.partitives = const <String>{},
    this.multipliers = const <String, double>{},
    this.homophones = const <String, String>{},
    this.lists = const <String>{},
    this.destinations = const <String>{},
    this.halves = const <String>{},
    this.removals = const <String>{},
    this.pickUps = const <String>{},
    this.reconsiders = const <String>{},
    this.closers = const <String>{},
    this.readOuts = const <String>{},
    this.commandsLast = false,
    this.productsLikeCommands = const <String>{},
  });

  /// Returns the lexicon for [language].
  factory of(SpokenLanguage language) => _byLanguage[language]!;

  /// [text] with the typographic apostrophes phones write, "j’ai", made
  /// plain: "j'ai".
  static String withPlainApostrophes(String text) =>
      text.replaceAll(RegExp('[\u2018\u2019\u02BC]'), "'");

  /// Whether [token] is part of asking rather than of what is asked for;
  /// "j'ai" is by its elided pronoun.
  bool asks(String token) {
    final lower = token.toLowerCase();
    final elided = lower.substring(0, lower.indexOf("'") + 1);
    return requestWords.contains(lower) || requestWords.contains(elided);
  }

  /// Words joining two things: "milk **and** bread".
  final Set<String> conjunctions;

  /// Words a request is made of rather than a product: pronouns, and the
  /// verbs of asking. "**il me faut** des œufs", "**can you add** milk". A
  /// closed set of words catches the many ways of asking that a list of
  /// whole phrases would miss.
  final Set<String> requestWords;

  /// Words a thing to buy starts with, however it was asked for: "can you
  /// add **some** milk", "peux-tu rajouter **du** lait".
  final Set<String> articles;

  /// The articles that ask for one thing, or some of one: "**du** lait".
  /// What follows is written in the singular, whatever was heard: "du
  /// laits" is milk.
  final Set<String> singularArticles;

  /// Words that, put before an article, ask for some of a thing: "**de**
  /// la farine".
  final Set<String> partitives;

  /// Words carrying no meaning on a shopping list: "a", "of", "du".
  final Set<String> fillers;

  /// Numbers as they are spoken.
  final Map<String, double> numbers;

  /// Words multiplying the amount said before them: "une **douzaine**".
  final Map<String, double> multipliers;

  /// Units as they are spoken, including their abbreviations.
  final Map<String, MeasurementUnit> units;

  /// Words naming the list itself: "add milk to the **list**".
  final Set<String> lists;

  /// Words saying where to put a thing: "add milk **to** the list".
  final Set<String> destinations;

  /// Words that open a removal rather than a request: "**remove** milk".
  final Set<String> removals;

  /// Words that say a thing was found: "**got** the bread".
  final Set<String> pickUps;

  /// Words that put a found thing back among those to find: "**untick** the
  /// milk"; said last, they may be two: "Milch **nicht gefunden**".
  final Set<String> reconsiders;

  /// Products whose name opens with a command word, lower-cased: "**quita
  /// manchas**" is a stain remover, not a removal.
  final Set<String> productsLikeCommands;

  /// Whether a command may also be said after what it is about, as German
  /// puts its verbs last: "Milch **abhaken**".
  final bool commandsLast;

  /// Words that end a command after what it is about: "hake die Milch
  /// **ab**", the particle of a verb that splits in two.
  final Set<String> closers;

  /// Whole questions asking to hear what is left to find, lower-cased and
  /// without punctuation: "**what's left**".
  final Set<String> readOuts;

  /// Words saying a half: of the measure after them, "**half** a kilo", or
  /// added to the amount before them, "un kilo et **demi**".
  final Set<String> halves;

  /// What the recogniser writes for a product that sounds like something
  /// else: "quatorze œufs" sounds like "14 e" in French.
  final Map<String, String> homophones;

  static const Map<SpokenLanguage, Lexicon>
  _byLanguage = <SpokenLanguage, Lexicon>{
    SpokenLanguage.english: Lexicon(
      removals: <String>{'remove', 'delete'},
      pickUps: <String>{'got', 'found', 'tick', 'check'},
      reconsiders: <String>{'untick', 'uncheck'},
      readOuts: <String>{
        "what's left",
        'what is left',
        "what's left to get",
        "what's left to buy",
        "what's left to find",
        'what remains',
        "what's still on the list",
        'read the list',
        'read out the list',
        'read me the list',
      },
      conjunctions: <String>{'and', 'plus'},
      lists: <String>{'list'},
      destinations: <String>{'to'},
      halves: <String>{'half'},
      requestWords: <String>{
        'i',
        "i'd",
        "i'm",
        'we',
        "we'd",
        'you',
        'me',
        'us',
        "let's",
        'need',
        'want',
        'would',
        'like',
        'could',
        'can',
        'please',
        'add',
        'buy',
        'get',
        'put',
        'grab',
        'pick',
        'up',
        'also',
        'to',
        'remember',
        'forget',
        "don't",
        'more',
        'some',
      },
      articles: <String>{'a', 'an', 'the', 'some'},
      singularArticles: <String>{'a', 'an'},
      fillers: <String>{'a', 'an', 'the', 'of', 'some', 'please'},
      multipliers: <String, double>{'dozen': 12},
      numbers: <String, double>{
        'one': 1,
        'two': 2,
        'three': 3,
        'four': 4,
        'five': 5,
        'six': 6,
        'seven': 7,
        'eight': 8,
        'nine': 9,
        'ten': 10,
        'eleven': 11,
        'twelve': 12,
        'dozen': 12,
      },
      units: <String, MeasurementUnit>{
        'l': MeasurementUnit.litre,
        'litre': MeasurementUnit.litre,
        'litres': MeasurementUnit.litre,
        'liter': MeasurementUnit.litre,
        'liters': MeasurementUnit.litre,
        'ml': MeasurementUnit.millilitre,
        'millilitre': MeasurementUnit.millilitre,
        'millilitres': MeasurementUnit.millilitre,
        'g': MeasurementUnit.gram,
        'gram': MeasurementUnit.gram,
        'grams': MeasurementUnit.gram,
        'kg': MeasurementUnit.kilogram,
        'kilo': MeasurementUnit.kilogram,
        'kilos': MeasurementUnit.kilogram,
        'kilogram': MeasurementUnit.kilogram,
        'kilograms': MeasurementUnit.kilogram,
        'pack': MeasurementUnit.pack,
        'packs': MeasurementUnit.pack,
        'packet': MeasurementUnit.pack,
        'packets': MeasurementUnit.pack,
        'box': MeasurementUnit.pack,
        'boxes': MeasurementUnit.pack,
        'carton': MeasurementUnit.pack,
        'cartons': MeasurementUnit.pack,
        'bottle': MeasurementUnit.bottle,
        'bottles': MeasurementUnit.bottle,
        'can': MeasurementUnit.can,
        'cans': MeasurementUnit.can,
        'tin': MeasurementUnit.can,
        'tins': MeasurementUnit.can,
        'jar': MeasurementUnit.jar,
        'jars': MeasurementUnit.jar,
        'bag': MeasurementUnit.bag,
        'bags': MeasurementUnit.bag,
      },
    ),
    SpokenLanguage.french: Lexicon(
      removals: <String>{'enlève', 'enlever', 'retire', 'supprime'},
      pickUps: <String>{'pris', 'trouvé', 'coche', 'cocher', 'coché'},
      reconsiders: <String>{'décoche', 'décocher'},
      conjunctions: <String>{'et'},
      lists: <String>{'liste'},
      destinations: <String>{'à'},
      halves: <String>{'demi'},
      readOuts: <String>{
        "qu'est-ce qu'il reste",
        "qu'est-ce qui reste",
        "qu'est-ce qu'il me reste",
        'il reste quoi',
        'il me reste quoi',
        'que reste-t-il',
        "ce qu'il reste",
        'lis la liste',
        'lire la liste',
        'lis-moi la liste',
      },
      requestWords: <String>{
        'je',
        "j'",
        'tu',
        'il',
        'elle',
        'on',
        'nous',
        'vous',
        'me',
        "m'",
        'moi',
        'te',
        'ai',
        'as',
        'a',
        'faut',
        'faudrait',
        'besoin',
        'veux',
        'voudrais',
        'peux',
        'pourrais',
        'peut',
        'que',
        "qu'",
        'ajoute',
        'ajouter',
        'rajoute',
        'rajouter',
        'achète',
        'acheter',
        'prends',
        'prendre',
        'mets',
        'mettre',
        'note',
        'noter',
        'aussi',
        'encore',
        'stp',
        'svp',
        "s'il",
        'plaît',
        'pense',
        'penser',
        'oublie',
        'oublier',
        'pas',
        "n'",
      },
      articles: <String>{'du', 'des', 'un', 'une', 'le', 'la', 'les'},
      singularArticles: <String>{'du', 'le', 'la'},
      partitives: <String>{'de'},
      multipliers: <String, double>{'douzaine': 12, 'douzaines': 12},
      fillers: <String>{
        'de',
        'du',
        'des',
        "d'",
        "l'",
        'la',
        'le',
        'les',
        "s'il",
        'te',
        'vous',
        'plaît',
        'plait',
        'merci',
        'puis',
        'avec',
      },
      numbers: <String, double>{
        'un': 1,
        'une': 1,
        'deux': 2,
        'trois': 3,
        'quatre': 4,
        'cinq': 5,
        'six': 6,
        'sept': 7,
        'huit': 8,
        'neuf': 9,
        'dix': 10,
        'onze': 11,
        'douze': 12,
      },
      units: <String, MeasurementUnit>{
        'l': MeasurementUnit.litre,
        'litre': MeasurementUnit.litre,
        'litres': MeasurementUnit.litre,
        'ml': MeasurementUnit.millilitre,
        'millilitre': MeasurementUnit.millilitre,
        'millilitres': MeasurementUnit.millilitre,
        'g': MeasurementUnit.gram,
        'gramme': MeasurementUnit.gram,
        'grammes': MeasurementUnit.gram,
        'kg': MeasurementUnit.kilogram,
        'kilo': MeasurementUnit.kilogram,
        'kilos': MeasurementUnit.kilogram,
        'kilogramme': MeasurementUnit.kilogram,
        'kilogrammes': MeasurementUnit.kilogram,
        'paquet': MeasurementUnit.pack,
        'paquets': MeasurementUnit.pack,
        'bouteille': MeasurementUnit.bottle,
        'bouteilles': MeasurementUnit.bottle,
        'boîte': MeasurementUnit.can,
        'boîtes': MeasurementUnit.can,
        'pot': MeasurementUnit.jar,
        'pots': MeasurementUnit.jar,
        'sachet': MeasurementUnit.bag,
        'sachets': MeasurementUnit.bag,
      },
      homophones: <String, String>{'e': 'œufs', 'eux': 'œufs', 'yeux': 'œufs'},
    ),
    SpokenLanguage.spanish: Lexicon(
      removals: <String>{'quita', 'borra', 'elimina'},
      productsLikeCommands: <String>{
        'quita manchas',
        'quita esmalte',
        'quita grasas',
        'quita cal',
        'quita pelusas',
      },
      pickUps: <String>{'cogí', 'compré', 'encontré', 'marca', 'marcar'},
      reconsiders: <String>{'desmarca', 'desmarcar'},
      conjunctions: <String>{'y', 'e'},
      lists: <String>{'lista'},
      destinations: <String>{'a'},
      halves: <String>{'medio', 'media'},
      readOuts: <String>{
        'qué falta',
        'que falta',
        'qué queda',
        'que queda',
        'qué me falta',
        'que me falta',
        'qué falta por comprar',
        'que falta por comprar',
        'lee la lista',
        'léeme la lista',
      },
      requestWords: <String>{
        'yo',
        'tú',
        'me',
        'nos',
        'necesito',
        'necesitamos',
        'quiero',
        'queremos',
        'hace',
        'falta',
        'hay',
        'que',
        'añade',
        'añadir',
        'compra',
        'comprar',
        'pon',
        'poner',
        'apunta',
        'apuntar',
        'también',
        'por',
        'favor',
        'puedes',
        'podrías',
        'no',
        'olvides',
      },
      articles: <String>{'un', 'una', 'unos', 'unas', 'el', 'la', 'los', 'las'},
      singularArticles: <String>{'el', 'la'},
      multipliers: <String, double>{'docena': 12, 'docenas': 12},
      fillers: <String>{
        'de',
        'del',
        'la',
        'el',
        'los',
        'las',
        'unos',
        'unas',
        'por',
        'favor',
      },
      numbers: <String, double>{
        'un': 1,
        'uno': 1,
        'una': 1,
        'dos': 2,
        'tres': 3,
        'cuatro': 4,
        'cinco': 5,
        'seis': 6,
        'siete': 7,
        'ocho': 8,
        'nueve': 9,
        'diez': 10,
        'once': 11,
        'doce': 12,
      },
      units: <String, MeasurementUnit>{
        'l': MeasurementUnit.litre,
        'litro': MeasurementUnit.litre,
        'litros': MeasurementUnit.litre,
        'ml': MeasurementUnit.millilitre,
        'mililitro': MeasurementUnit.millilitre,
        'mililitros': MeasurementUnit.millilitre,
        'g': MeasurementUnit.gram,
        'gramo': MeasurementUnit.gram,
        'gramos': MeasurementUnit.gram,
        'kg': MeasurementUnit.kilogram,
        'kilo': MeasurementUnit.kilogram,
        'kilos': MeasurementUnit.kilogram,
        'kilogramo': MeasurementUnit.kilogram,
        'kilogramos': MeasurementUnit.kilogram,
        'paquete': MeasurementUnit.pack,
        'paquetes': MeasurementUnit.pack,
        'botella': MeasurementUnit.bottle,
        'botellas': MeasurementUnit.bottle,
        'lata': MeasurementUnit.can,
        'latas': MeasurementUnit.can,
        'tarro': MeasurementUnit.jar,
        'tarros': MeasurementUnit.jar,
        'bote': MeasurementUnit.jar,
        'botes': MeasurementUnit.jar,
        'bolsa': MeasurementUnit.bag,
        'bolsas': MeasurementUnit.bag,
      },
    ),
    SpokenLanguage.german: Lexicon(
      removals: <String>{
        'entferne',
        'lösche',
        'streiche',
        'entfernen',
        'löschen',
        'streichen',
      },
      pickUps: <String>{
        'hake',
        'markiere',
        'abhaken',
        'abgehakt',
        'gefunden',
        'genommen',
      },
      halves: <String>{'halb', 'halbe', 'halbes', 'halben'},
      reconsiders: <String>{
        'entmarkiere',
        'nicht gefunden',
        'zurücklegen',
        'zurück',
      },
      closers: <String>{'ab'},
      commandsLast: true,
      conjunctions: <String>{'und'},
      lists: <String>{'einkaufsliste', 'liste'},
      destinations: <String>{'auf'},
      readOuts: <String>{
        'was fehlt',
        'was fehlt noch',
        'was bleibt',
        'was ist noch übrig',
        'was muss ich noch kaufen',
        'lies die liste',
        'lies die liste vor',
        'lies mir die liste vor',
      },
      requestWords: <String>{
        'ich',
        'wir',
        'du',
        'mir',
        'uns',
        'brauche',
        'brauchen',
        'will',
        'möchte',
        'möchten',
        'kaufe',
        'kaufen',
        'kauf',
        'hol',
        'hole',
        'holen',
        'nimm',
        'nehmen',
        'bitte',
        'noch',
        'auch',
        'schreib',
        'schreibe',
        'auf',
        'kannst',
        'könntest',
        'muss',
        'müssen',
        'hinzufügen',
        'leg',
        'lege',
        'vergiss',
        'nicht',
      },
      articles: <String>{
        'ein',
        'eine',
        'einen',
        'etwas',
        'der',
        'die',
        'das',
        'den',
      },
      fillers: <String>{'der', 'die', 'das', 'von', 'bitte'},
      multipliers: <String, double>{'dutzend': 12},
      numbers: <String, double>{
        'ein': 1,
        'eine': 1,
        'eins': 1,
        'zwei': 2,
        'drei': 3,
        'vier': 4,
        'fünf': 5,
        'fuenf': 5,
        'sechs': 6,
        'sieben': 7,
        'acht': 8,
        'neun': 9,
        'zehn': 10,
        'elf': 11,
        'zwölf': 12,
        'zwoelf': 12,
      },
      units: <String, MeasurementUnit>{
        'l': MeasurementUnit.litre,
        'liter': MeasurementUnit.litre,
        'ml': MeasurementUnit.millilitre,
        'milliliter': MeasurementUnit.millilitre,
        'g': MeasurementUnit.gram,
        'gramm': MeasurementUnit.gram,
        'kg': MeasurementUnit.kilogram,
        'kilo': MeasurementUnit.kilogram,
        'kilogramm': MeasurementUnit.kilogram,
        'packung': MeasurementUnit.pack,
        'packungen': MeasurementUnit.pack,
        'flasche': MeasurementUnit.bottle,
        'flaschen': MeasurementUnit.bottle,
        'dose': MeasurementUnit.can,
        'dosen': MeasurementUnit.can,
        'glas': MeasurementUnit.jar,
        'gläser': MeasurementUnit.jar,
        'beutel': MeasurementUnit.bag,
        'tüte': MeasurementUnit.bag,
        'tüten': MeasurementUnit.bag,
        'stück': MeasurementUnit.piece,
        'stueck': MeasurementUnit.piece,
      },
    ),
  };
}
