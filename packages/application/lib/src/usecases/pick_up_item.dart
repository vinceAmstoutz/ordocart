import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Ticks an item into the basket.
class PickUpItem extends ItemAction {
  /// Creates the use case.
  const new({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.pickUp(itemId);
}
