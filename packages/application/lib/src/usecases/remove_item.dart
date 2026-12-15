import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Takes an item off the list because it should never have been on it.
class RemoveItem extends ItemAction {
  /// Creates the use case.
  const new({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.remove(itemId);
}
