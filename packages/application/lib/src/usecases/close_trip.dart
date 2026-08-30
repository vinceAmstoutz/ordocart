import 'package:domain/domain.dart';

import '../ports/clock.dart';
import '../ports/id_factory.dart';
import '../ports/shopping_list_repository.dart';
import 'item_action.dart';

/// Finishes the trip and carries what the shop lacked to a fresh list.
class CloseTrip {
  /// Creates the use case.
  const CloseTrip({
    required ShoppingListRepository lists,
    required Clock clock,
    required IdFactory ids,
  })  : _lists = lists,
        _clock = clock,
        _ids = ids;

  final ShoppingListRepository _lists;
  final Clock _clock;
  final IdFactory _ids;

  /// Closes the open list and returns the list carrying the leftovers, or null
  /// when nothing was left over.
  Future<ShoppingList?> call() async {
    final ShoppingList? open = await _lists.findOpen();
    if (open == null) {
      throw const NoListBeingShopped();
    }

    final ListClosure closure = open.close();
    await _lists.save(closure.list);

    if (closure.notStocked.isEmpty) {
      return null;
    }

    final DateTime now = _clock.now();
    var next = ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
    );

    // Carried items get fresh identities: they are new lines on a new trip,
    // and reusing the old ones would tie two lists to the same item.
    for (final ShoppingItem missing in closure.notStocked) {
      next = next.add(
        ShoppingItem.pending(
          id: _ids.create<ShoppingItem>(),
          label: missing.label,
          quantity: missing.quantity,
          sectionId: missing.sectionId,
        ),
      );
    }

    await _lists.save(next);
    return next;
  }
}
