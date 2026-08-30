import 'package:domain/domain.dart';

import '../ports/shopping_list_repository.dart';
import '../ports/store_layout_repository.dart';

/// The list as it should be read while walking a shop.
class WalkTheList {
  /// Creates the use case.
  const WalkTheList({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
  })  : _lists = lists,
        _layouts = layouts;

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;

  /// Returns what is on the open list, ordered by the shop being walked.
  ///
  /// With no shop chosen the order things were thought of is kept. It is not a
  /// worse order, just a different one, and inventing an arbitrary sort would
  /// be harder to follow than the order the shopper themselves produced.
  Future<List<ShoppingItem>> call() async {
    final ShoppingList? list = await _lists.findOpen();
    if (list == null) {
      return const <ShoppingItem>[];
    }

    final StoreLayout? shop = await _layouts.findActive();
    if (shop == null) {
      return list.items;
    }

    return WalkingOrder(shop).sort(list.items);
  }
}
