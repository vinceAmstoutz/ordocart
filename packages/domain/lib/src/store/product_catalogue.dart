import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/store/store_section.dart';
import 'package:domain/src/voice/spoken_language.dart';
import 'package:meta/meta.dart';

/// Knows which usual aisle common products are found in, so that a list is
/// in walking order before the shopper has filed anything themselves.
///
/// Products are looked up in the language they were said in: "pan" is
/// bread in Spanish, but a frying pan in English.
@immutable
class ProductCatalogue {
  /// Creates a catalogue over its aisles: for each language, lower-case
  /// product names and the aisle each is found in; and over the [_brands]
  /// among those names, which a shopper says after the product they make.
  const new(
    this._aisles, {
    this._brands = const <SpokenLanguage, Set<String>>{},
  });

  final Map<SpokenLanguage, Map<String, SeededSection>> _aisles;

  final Map<SpokenLanguage, Set<String>> _brands;

  static const int _typoMinLength = 5;

  /// The usual aisle of [label].
  ///
  /// The longest name the catalogue knows decides, so "orange juice" is a
  /// drink rather than a fruit; among names as long, the first said does:
  /// "œufs bio" are eggs.
  SeededSection? aisleOf(ItemLabel label, SpokenLanguage language) {
    final aisles = _aisles[language] ?? const <String, SeededSection>{};
    final words = label.value.toLowerCase().split(' ');
    for (var length = words.length; length > 0; length--) {
      for (var start = 0; start + length <= words.length; start++) {
        final name = words.sublist(start, start + length).join(' ');
        if (_named(aisles, name) case final SeededSection aisle) {
          return aisle;
        }
      }
    }
    return null;
  }

  /// How many of [words], from [start], make the longest product name the
  /// catalogue knows in [language]; 0 when no name starts there.
  int longestNameAt(List<String> words, int start, SpokenLanguage language) {
    final aisles = _aisles[language] ?? const <String, SeededSection>{};
    for (var end = words.length; end > start; end--) {
      final name = words.sublist(start, end).join(' ').toLowerCase();
      if (_named(aisles, name) != null) return end - start;
    }
    return 0;
  }

  /// Whether [name] is a brand rather than a product of its own:
  /// "herta" in "jambon herta".
  bool isBrand(String name, SpokenLanguage language) =>
      _brands[language]?.contains(name) ?? false;

  /// [name] in the singular when the catalogue lists it so: "laits" is
  /// "lait"; [name] itself otherwise, so "riz" keeps its last letter.
  String singularOf(String name, SpokenLanguage language) {
    final singular = name.replaceFirst(RegExp(r's$'), '');
    final listed = _aisles[language] ?? const <String, SeededSection>{};
    return listed.containsKey(singular) ? singular : name;
  }

  /// A name is listed in the plural ("breads") or the singular
  /// ("croissant"), whichever the shopper says: "bread", "croissants". A
  /// name of several words takes the plural on its first: "pomme de terre"
  /// is "pommes de terre".
  SeededSection? _named(Map<String, SeededSection> aisles, String name) =>
      aisles[name] ??
      aisles['${name}s'] ??
      (name.endsWith('s')
          ? aisles[name.substring(0, name.length - 1)]
          : null) ??
      aisles[name.replaceFirst(' ', 's ')] ??
      _slip(aisles, name);

  /// The aisle of the listed name [name] is a slip of, in the singular or
  /// the plural. Short words are words in their own right ("se" is not
  /// "sel"), so only a name of [_typoMinLength] letters or more is read as
  /// a slip.
  SeededSection? _slip(Map<String, SeededSection> aisles, String name) =>
      name.length < _typoMinLength
      ? null
      : _missingALetter(aisles, name) ?? _missingALetter(aisles, '${name}s');

  /// The aisle of the listed name [name] is written from with one letter
  /// missing, as a hurried shopper types it: "champigons" is "champignons".
  SeededSection? _missingALetter(
    Map<String, SeededSection> aisles,
    String name,
  ) {
    for (final MapEntry(key: listed, value: aisle) in aisles.entries) {
      if (listed.length == name.length + 1 && _dropsALetter(listed, name)) {
        return aisle;
      }
    }
    return null;
  }

  /// Whether [name] is [listed] with one letter left out, after the first:
  /// a word missing its first letter is most often a word of its own, as
  /// "einen" is beside "leinen".
  bool _dropsALetter(String listed, String name) {
    var same = 0;
    while (same < name.length && listed[same] == name[same]) {
      same++;
    }
    return same > 0 && listed.substring(same + 1) == name.substring(same);
  }
}
