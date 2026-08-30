import 'package:domain/domain.dart';

import 'item_action.dart';

/// Takes an item off the list because it should never have been on it.
class RemoveItem extends ItemAction {
  /// Creates the use case.
  const RemoveItem({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.remove(itemId);
}
