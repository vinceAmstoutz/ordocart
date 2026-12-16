import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// The list as it should be read while walking a shop.
class WalkTheList {
  /// Creates the use case.
  const new({required this._lists, required this._layouts});

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;

  /// Returns what is on the open list, ordered by the shop being walked.
  ///
  /// With no shop chosen the order things were thought of is kept. It is not a
  /// worse order, just a different one, and inventing an arbitrary sort would
  /// be harder to follow than the order the shopper themselves produced.
  Future<List<ShoppingItem>> call() async {
    final shop = await _layouts.findActive();
    final list = await _lists.openFor(shop?.id);
    if (list == null) {
      return const <ShoppingItem>[];
    }

    if (shop == null) {
      return list.items;
    }

    return WalkingOrder(shop).sort(list.items);
  }
}
