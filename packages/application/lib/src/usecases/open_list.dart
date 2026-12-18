import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Opens the list of the shop being walked, named after the month, unless
/// one is open already: a trip can start before anything is on it, and the
/// shop picked for it is then kept.
class OpenList {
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

  /// Returns the list being shopped, opening it first when there is none.
  Future<ShoppingList> call() async {
    final shop = await _layouts.findActive();
    return await _lists.openFor(shop?.id) ?? await startFor(shop);
  }

  /// Opens a new list for [shop], the caller knowing none is open for it.
  Future<ShoppingList> startFor(StoreLayout? shop) async {
    final now = _clock.now();
    final opened = ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
      shopId: shop?.id,
    );
    await _lists.save(opened);
    return opened;
  }
}
