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
  });

  /// Returns the lexicon for [language].
  factory of(SpokenLanguage language) => _byLanguage[language]!;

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

  /// What the recogniser writes for a product that sounds like something
  /// else: "quatorze œufs" sounds like "14 e" in French.
  final Map<String, String> homophones;

  static const Map<SpokenLanguage, Lexicon>
  _byLanguage = <SpokenLanguage, Lexicon>{
    SpokenLanguage.english: Lexicon(
      conjunctions: <String>{'and', 'plus'},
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
      },
    ),
    SpokenLanguage.french: Lexicon(
      conjunctions: <String>{'et'},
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
      fillers: <String>{'de', 'du', 'des', "d'", "l'", 'la', 'le', 'les'},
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
      },
      homophones: <String, String>{'e': 'œufs', 'eux': 'œufs'},
    ),
    SpokenLanguage.spanish: Lexicon(
      conjunctions: <String>{'y', 'e'},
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
      },
      articles: <String>{'un', 'una', 'unos', 'unas', 'el', 'la', 'los', 'las'},
      singularArticles: <String>{'el', 'la'},
      multipliers: <String, double>{'docena': 12, 'docenas': 12},
      fillers: <String>{'de', 'del', 'la', 'el', 'los', 'las', 'por', 'favor'},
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
      },
    ),
    SpokenLanguage.german: Lexicon(
      conjunctions: <String>{'und'},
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
        'stück': MeasurementUnit.piece,
        'stueck': MeasurementUnit.piece,
      },
    ),
  };
}
