import 'package:domain/domain.dart';

import 'item_action.dart';

/// Flags an item the shop did not have today.
class MarkItemNotStocked extends ItemAction {
  /// Creates the use case.
  const MarkItemNotStocked({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.markNotStocked(itemId);
}
