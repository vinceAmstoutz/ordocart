import 'package:domain/domain.dart';

import '../ports/section_memory.dart';
import '../ports/shopping_list_repository.dart';
import '../ports/store_layout_repository.dart';
import 'item_action.dart';

/// Files an item under a part of the shop, and remembers it for next time.
///
/// The remembering is the point. Choosing an aisle once should be the last
/// time that thing has to be filed by hand.
class FileItemUnderSection {
  /// Creates the use case.
  const FileItemUnderSection({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
    required SectionMemory memory,
  })  : _lists = lists,
        _layouts = layouts,
        _memory = memory;

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;

  /// Files [itemId] under [sectionId] on the list being shopped.
  Future<ShoppingList> call(
    Id<ShoppingItem> itemId,
    Id<StoreSection> sectionId,
  ) async {
    final ShoppingList? list = await _lists.findOpen();
    if (list == null) {
      throw const NoListBeingShopped();
    }

    final ShoppingList filed = list.fileUnder(itemId, sectionId);
    await _lists.save(filed);

    final StoreLayout? shop = await _layouts.findActive();
    if (shop != null) {
      final ShoppingItem item = filed.items.firstWhere(
        (ShoppingItem candidate) => candidate.id == itemId,
      );
      await _memory.remember(item.label, sectionId, shop.id);
    }

    return filed;
  }
}
