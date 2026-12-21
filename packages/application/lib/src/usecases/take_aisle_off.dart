import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/remove_section.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What taking an aisle off a shop took away, kept so the shopper can undo
/// it.
@immutable
final class AisleRemoval {
  /// Records that [section] was walked at [position] in the shop [layoutId].
  const new({
    required this.layoutId,
    required this.section,
    required this.position,
  });

  /// The shop it was in.
  final Id<StoreLayout> layoutId;

  /// The aisle as it was.
  final StoreSection section;

  /// Where it was walked in the shop.
  final int position;
}

/// Takes an aisle off a shop, keeping what is needed to put it back.
class TakeAisleOff {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Takes [sectionId] off the shop [layoutId] and returns what was taken
  /// off, to undo it.
  Future<AisleRemoval> call(
    Id<StoreLayout> layoutId,
    Id<StoreSection> sectionId,
  ) async {
    final shop = await _layouts.shop(layoutId);
    final position = shop.positionOf(sectionId)!;
    await RemoveSection(layouts: _layouts)(layoutId, sectionId);
    return AisleRemoval(
      layoutId: layoutId,
      section: shop.sections[position],
      position: position,
    );
  }
}
