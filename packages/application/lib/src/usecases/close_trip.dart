import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// A trip just finished, kept so the shopper can undo finishing it.
@immutable
final class FinishedTrip {
  /// Records that [list] was finished, its leftovers carried to [carried].
  const new({required this.list, this.carried});

  /// The list as it was before it was finished.
  final ShoppingList list;

  /// The list the leftovers were carried to, if anything was left over.
  final ShoppingList? carried;
}

/// Finishes the trip and carries what the shop lacked to a fresh list.
class CloseTrip {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._clock,
    required this._ids,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final Clock _clock;
  final IdFactory _ids;

  /// Closes the open list and returns what was done, to undo it.
  Future<FinishedTrip> call() async {
    final shop = await _layouts.findActive();
    final open = await _lists.openFor(shop?.id);
    if (open == null) {
      throw const NoListBeingShopped();
    }

    final closure = open.close();
    if (closure.notStocked.isEmpty) {
      await _lists.save(closure.list);
      return FinishedTrip(list: open);
    }

    final now = _clock.now();
    var next = ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
      shopId: open.shopId,
    );

    // Carried items get fresh identities: they are new lines on a new trip,
    // and reusing the old ones would tie two lists to the same item.
    for (final missing in closure.notStocked) {
      next = next.add(
        ShoppingItem.restored(
          id: _ids.create<ShoppingItem>(),
          label: missing.label,
          quantity: missing.quantity,
          status: ItemStatus.pending,
          sectionId: missing.sectionId,
          note: missing.note,
        ),
      );
    }

    // Together: a trip finished without its leftovers carried loses them.
    await _lists.saveAll([closure.list, next]);
    return FinishedTrip(list: open, carried: next);
  }
}
