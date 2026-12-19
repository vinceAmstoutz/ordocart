import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What a removal took off a list, kept so the shopper can undo it.
@immutable
final class Removal {
  /// Records that [item] was at [position] on the list [listId].
  const new({required this.listId, required this.item, required this.position});

  /// The list it was on.
  final Id<ShoppingList> listId;

  /// The line as it was.
  final ShoppingItem item;

  /// Where it stood on the list.
  final int position;
}

/// Takes an item off the list because it should never have been on it.
class RemoveItem {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Removes [itemId] and returns what was removed, to undo it.
  Future<Removal> call(Id<ShoppingItem> itemId) async {
    final list = await _lists.openWith(itemId);
    final position = list.items.indexWhere((item) => item.id == itemId);
    await _lists.save(list.remove(itemId));
    return Removal(
      listId: list.id,
      item: list.items[position],
      position: position,
    );
  }
}
