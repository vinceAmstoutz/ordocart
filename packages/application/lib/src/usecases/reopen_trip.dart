import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/close_trip.dart';

/// Undoes finishing a trip: the list is open again, as it was, and the list
/// its leftovers were carried to is gone.
class ReopenTrip {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Reopens the list [trip] finished.
  Future<void> call(FinishedTrip trip) async {
    switch (trip.carried) {
      case final carried?:
        await _lists.discard(carried.id, keeping: trip.list);
      case null:
        await _lists.save(trip.list);
    }
  }
}
