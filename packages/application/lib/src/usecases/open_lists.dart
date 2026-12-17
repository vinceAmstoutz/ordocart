import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:domain/domain.dart';

/// Raised when something is asked of the current list and there is not one.
class NoListBeingShopped implements Exception {
  /// Creates the failure.
  const new();
}

/// Picks one of the lists still being shopped: each shop has its own.
extension OpenLists on ShoppingListRepository {
  /// The open list walked in [shopId], or the one tied to no shop when
  /// [shopId] is null; null when there is none.
  ///
  /// A shop with no list of its own takes the one kept before any shop
  /// existed, so what was listed then is not stranded.
  Future<ShoppingList?> openFor(Id<StoreLayout>? shopId) async {
    final open = await findOpen();
    ShoppingList? unscoped;
    for (final list in open) {
      if (list.shopId == shopId) return list;
      if (list.shopId == null) unscoped = list;
    }
    return shopId == null ? null : unscoped?.walkedIn(shopId);
  }

  /// The open list [itemId] is on.
  Future<ShoppingList> openWith(Id<ShoppingItem> itemId) async {
    for (final list in await findOpen()) {
      if (list.items.any((item) => item.id == itemId)) return list;
    }
    throw const NoListBeingShopped();
  }
}
