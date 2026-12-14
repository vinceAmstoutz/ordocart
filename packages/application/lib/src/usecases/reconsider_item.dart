import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Puts an item back among those still to be found.
class ReconsiderItem extends ItemAction {
  /// Creates the use case.
  const new({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.reconsider(itemId);
}
