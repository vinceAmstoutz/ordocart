import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/store/store_section.dart';
import 'package:meta/meta.dart';

/// Knows which usual aisle common products are found in, so that a list is
/// in walking order before the shopper has filed anything themselves.
///
/// Products are known in every language of the app at once: a shopper may
/// say "Eier" with the app in French, and the word means the same aisle.
@immutable
class ProductCatalogue {
  /// Creates a catalogue over its aisles: lower-case product names and the
  /// aisle each is found in.
  const new(this._aisles);

  final Map<String, SeededSection> _aisles;

  /// The usual aisle of [label].
  ///
  /// The longest name the catalogue knows decides, so "orange juice" is a
  /// drink rather than a fruit; among names as long, the first said does:
  /// "œufs bio" are eggs.
  SeededSection? aisleOf(ItemLabel label) {
    final words = label.value.toLowerCase().split(' ');
    for (var length = words.length; length > 0; length--) {
      for (var start = 0; start + length <= words.length; start++) {
        final name = words.sublist(start, start + length).join(' ');
        if (_named(name) case final SeededSection aisle) {
          return aisle;
        }
      }
    }
    return null;
  }

  /// Names are mostly listed in the plural ("breads"), but a shopper often
  /// says one: "bread".
  SeededSection? _named(String name) => _aisles[name] ?? _aisles['${name}s'];
}
