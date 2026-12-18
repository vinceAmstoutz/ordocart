import 'package:application/src/ports/section_memory.dart';
import 'package:domain/domain.dart';

/// Finds the aisle of a shop where a product is likely to be.
class AisleFinder {
  /// Creates the finder from what the shopper filed before and the [_catalogue]
  /// of common products.
  const new({required this._memory, required this._catalogue});

  final SectionMemory _memory;
  final ProductCatalogue _catalogue;

  /// The aisle [label] was last found in, when a shop is being walked and the
  /// shopper has filed it before, else the shop's usual aisle for it. Unknown
  /// things stay unfiled and sort to the end of the walk.
  Future<Id<StoreSection>?> aisleOf(
    ItemLabel label,
    SpokenLanguage language,
    StoreLayout? shop,
  ) async {
    if (shop == null) {
      return null;
    }
    final recalled = await _memory.recall(label, shop.id);
    // An aisle taken off the shop since is no place to file it any more.
    if (recalled != null && shop.positionOf(recalled) != null) return recalled;
    return _usualAisle(label, language, shop);
  }

  Id<StoreSection>? _usualAisle(
    ItemLabel label,
    SpokenLanguage language,
    StoreLayout shop,
  ) {
    final aisle = _catalogue.aisleOf(label, language);
    if (aisle == null) {
      return null;
    }
    for (final section in shop.sections) {
      if (section.seededFrom == aisle) {
        return section.id;
      }
    }
    return null;
  }
}
