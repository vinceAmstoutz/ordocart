import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Moves an item to the list of another shop, opening that list if needed.
class MoveItemToShop {
  /// Creates the use case against [_lists].
  const new({required this._lists, required this._clock, required this._ids});

  final ShoppingListRepository _lists;
  final Clock _clock;
  final IdFactory _ids;

  /// Takes [itemId] off its list and puts it on the open list of [shopId].
  Future<void> call(Id<ShoppingItem> itemId, Id<StoreLayout> shopId) async {
    final from = await _lists.openWith(itemId);
    final item = from.items.firstWhere((candidate) => candidate.id == itemId);
    final found = await _lists.openFor(shopId);
    // The list kept before any shop is offered to every shop without one:
    // the item still needs a list of its own there.
    final to = found == null || found.id == from.id ? _openList(shopId) : found;
    await _lists.saveAll([from.remove(itemId), to.add(item)]);
  }

  ShoppingList _openList(Id<StoreLayout> shopId) {
    final now = _clock.now();
    return ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
      shopId: shopId,
    );
  }
}
