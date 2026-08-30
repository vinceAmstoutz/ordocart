import 'package:domain/domain.dart';

import 'item_action.dart';

/// Puts an item back among those still to be found.
class ReconsiderItem extends ItemAction {
  /// Creates the use case.
  const ReconsiderItem({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.reconsider(itemId);
}
