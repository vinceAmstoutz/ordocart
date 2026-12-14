import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Files an item under a part of the shop, and remembers it for next time.
///
/// The remembering is the point. Choosing an aisle once should be the last
/// time that thing has to be filed by hand.
class FileItemUnderSection {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._memory,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;

  /// Files [itemId] under [sectionId] on the list being shopped.
  Future<ShoppingList> call(
    Id<ShoppingItem> itemId,
    Id<StoreSection> sectionId,
  ) async {
    final list = await _lists.findOpen();
    if (list == null) {
      throw const NoListBeingShopped();
    }

    final filed = list.fileUnder(itemId, sectionId);
    await _lists.save(filed);

    final shop = await _layouts.findActive();
    if (shop != null) {
      final item = filed.items.firstWhere(
        (candidate) => candidate.id == itemId,
      );
      await _memory.remember(item.label, sectionId, shop.id);
    }

    return filed;
  }
}
