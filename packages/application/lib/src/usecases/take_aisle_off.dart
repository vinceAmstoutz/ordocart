import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:application/src/usecases/remove_section.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What taking an aisle off a shop took away, kept so the shopper can undo
/// it.
@immutable
final class AisleRemoval {
  /// Records that [section] was walked at [position] in the shop [layoutId],
  /// the items [filed] under it on the shop's list.
  const new({
    required this.layoutId,
    required this.section,
    required this.position,
    required this.filed,
  });

  /// The shop it was in.
  final Id<StoreLayout> layoutId;

  /// The aisle as it was.
  final StoreSection section;

  /// Where it was walked in the shop.
  final int position;

  /// The items of the shop's list filed under it: once it is gone, they may
  /// be filed elsewhere.
  final List<Id<ShoppingItem>> filed;
}

/// Takes an aisle off a shop, keeping what is needed to put it back.
class TakeAisleOff {
  /// Creates the use case.
  const new({required this._layouts, required this._lists});

  final StoreLayoutRepository _layouts;
  final ShoppingListRepository _lists;

  /// Takes [sectionId] off the shop [layoutId] and returns what was taken
  /// off, to undo it.
  Future<AisleRemoval> call(
    Id<StoreLayout> layoutId,
    Id<StoreSection> sectionId,
  ) async {
    final shop = await _layouts.shop(layoutId);
    final position = shop.positionOf(sectionId)!;
    final list = await _lists.openFor(layoutId);
    await RemoveSection(layouts: _layouts)(layoutId, sectionId);
    return AisleRemoval(
      layoutId: layoutId,
      section: shop.sections[position],
      position: position,
      filed: [
        for (final item in list?.items ?? const <ShoppingItem>[])
          if (item.sectionId == sectionId) item.id,
      ],
    );
  }
}
