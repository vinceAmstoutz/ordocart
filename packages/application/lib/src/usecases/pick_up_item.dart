import 'package:domain/domain.dart';

import 'item_action.dart';

/// Ticks an item into the basket.
class PickUpItem extends ItemAction {
  /// Creates the use case.
  const PickUpItem({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.pickUp(itemId);
}
