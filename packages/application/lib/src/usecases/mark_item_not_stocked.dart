import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Flags an item the shop did not have today.
class MarkItemNotStocked extends ItemAction {
  /// Creates the use case.
  const new({required super.lists});

  @override
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId) =>
      list.markNotStocked(itemId);
}
