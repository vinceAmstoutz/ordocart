import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_list.dart';
import 'package:domain/domain.dart';

/// Puts what a finished trip held back on the list being shopped, so a
/// regular shop is one tap.
class ShopAgain {
  /// Creates the use case.
  new({
    required this._lists,
    required StoreLayoutRepository layouts,
    required Clock clock,
    required this._ids,
  }) : _openList = OpenList(
         lists: _lists,
         layouts: layouts,
         clock: clock,
         ids: _ids,
       );

  final ShoppingListRepository _lists;
  final OpenList _openList;
  final IdFactory _ids;

  /// Adds every item of [past] to the list being shopped, opening one when
  /// none is, and returns that list.
  Future<ShoppingList> call(ShoppingList past) async {
    var list = await _openList();
    // Fresh identities: they are new lines on a new trip, and reusing the old
    // ones would tie two lists to the same item.
    for (final item in past.items) {
      list = list.add(
        ShoppingItem.restored(
          id: _ids.create<ShoppingItem>(),
          label: item.label,
          quantity: item.quantity,
          status: ItemStatus.pending,
          // An aisle belongs to its shop: elsewhere it means nothing.
          sectionId: past.shopId == list.shopId ? item.sectionId : null,
          note: item.note,
        ),
      );
    }
    await _lists.save(list);
    return list;
  }
}
