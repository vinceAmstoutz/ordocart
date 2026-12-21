import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/close_trip.dart';
import 'package:domain/domain.dart';

/// Undoes finishing a trip: the list is open again, as it was, and the list
/// its leftovers were carried to is gone, but for what was added to it since,
/// which is put back on the reopened list. A list opened for the shop since,
/// nothing having been carried, is taken in the same way.
class ReopenTrip {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Reopens the list [trip] finished.
  Future<void> call(FinishedTrip trip) async {
    switch (trip.carried) {
      case final carried?:
        await _lists.discard(
          carried.id,
          keeping: await _withAddedSince(carried, trip.list),
        );
      case null:
        await _reopenTakingIn(trip.list);
    }
  }

  /// Reopens [reopened], taking in the list opened for its shop since it was
  /// finished, if one was, as a shop is shopped one list at a time.
  Future<void> _reopenTakingIn(ShoppingList reopened) async {
    final since = (await _lists.findOpen())
        .where(
          (list) => list.shopId == reopened.shopId && list.id != reopened.id,
        )
        .firstOrNull;
    if (since == null) {
      await _lists.save(reopened);
      return;
    }
    await _lists.discard(
      since.id,
      keeping: since.items.fold<ShoppingList>(
        reopened,
        (list, item) => list.add(item),
      ),
    );
  }

  Future<ShoppingList> _withAddedSince(
    ShoppingList carried,
    ShoppingList reopened,
  ) async {
    final carriedThen = <Id<ShoppingItem>>{
      for (final item in carried.items) item.id,
    };
    final carriedNow = (await _lists.findOpen()).where(
      (list) => list.id == carried.id,
    );
    return carriedNow
        .expand((list) => list.items)
        .where((item) => !carriedThen.contains(item.id))
        .fold<ShoppingList>(reopened, (list, item) => list.add(item));
  }
}
