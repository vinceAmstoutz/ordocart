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
    required this.requests,
    required this.fillers,
    required this.numbers,
    required this.units,
  });

  /// Returns the lexicon for [language].
  factory of(SpokenLanguage language) => _byLanguage[language]!;

  /// Words joining two things: "milk **and** bread".
  final Set<String> conjunctions;

  /// Ways of asking said before what to buy: "**il me faut** des œufs".
  final Set<String> requests;

  /// Words carrying no meaning on a shopping list: "a", "of", "du".
  final Set<String> fillers;

  /// Numbers as they are spoken.
  final Map<String, double> numbers;

  /// Units as they are spoken, including their abbreviations.
  final Map<String, MeasurementUnit> units;

  /// Matches any conjunction as a whole word.
  RegExp get conjunctionPattern => RegExp(
    r'\s+(?:' + conjunctions.join('|') + r')\s+',
    caseSensitive: false,
  );

  /// Matches a request at the start of what was said.
  RegExp get requestPattern =>
      RegExp(r'^\s*(?:' + requests.join('|') + r')\s+', caseSensitive: false);

  static const Map<SpokenLanguage, Lexicon> _byLanguage =
      <SpokenLanguage, Lexicon>{
        SpokenLanguage.english: Lexicon(
          conjunctions: <String>{'and', 'plus'},
          requests: <String>{'i need', 'we need', 'add', 'buy'},
          fillers: <String>{'a', 'an', 'the', 'of', 'some', 'please'},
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
          requests: <String>{
            'il me faut',
            'il faut',
            "j'ai besoin",
            'ajoute',
            'achète',
          },
          fillers: <String>{'de', 'du', 'des', "d'", 'la', 'le', 'les'},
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
        ),
        SpokenLanguage.spanish: Lexicon(
          conjunctions: <String>{'y', 'e'},
          requests: <String>{'necesito', 'necesitamos', 'añade', 'compra'},
          fillers: <String>{
            'de',
            'del',
            'la',
            'el',
            'los',
            'las',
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
          },
        ),
        SpokenLanguage.german: Lexicon(
          conjunctions: <String>{'und'},
          requests: <String>{'ich brauche', 'wir brauchen', 'kaufe'},
          fillers: <String>{'der', 'die', 'das', 'von', 'bitte'},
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
