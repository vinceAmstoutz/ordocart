import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// Raised when something is asked of the current list and there is not one.
class NoListBeingShopped implements Exception {
  /// Creates the failure.
  const new();
}

/// Shared shape of the use cases that change one item on the open list.
///
/// Each of these is a distinct intention from the shopper's side, so each gets
/// its own type rather than one use case taking an enum — which would push the
/// aggregate's vocabulary out into the presentation layer. What they share is
/// only the load-change-store sequence, which lives here.
abstract class ItemAction {
  /// Creates the action against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Applies the change to [itemId] and returns the list as it now stands.
  Future<ShoppingList> call(Id<ShoppingItem> itemId) async {
    final list = await _lists.findOpen();
    if (list == null) {
      throw const NoListBeingShopped();
    }

    final changed = apply(list, itemId);
    await _lists.save(changed);
    return changed;
  }

  /// The change this action makes.
  @protected
  ShoppingList apply(ShoppingList list, Id<ShoppingItem> itemId);
}
