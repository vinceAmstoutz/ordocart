import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Moves an item to the list of another shop, opening that list if needed,
/// and files it where that shop keeps it.
class MoveItemToShop {
  /// Creates the use case.
  new({
    required this._lists,
    required this._layouts,
    required SectionMemory memory,
    required ProductCatalogue catalogue,
    required this._clock,
    required this._ids,
  }) : _aisles = AisleFinder(memory: memory, catalogue: catalogue);

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final AisleFinder _aisles;
  final Clock _clock;
  final IdFactory _ids;

  /// Takes [itemId] off its list and puts it on the open list of [shopId],
  /// filed by the names of [language].
  Future<void> call(
    Id<ShoppingItem> itemId,
    Id<StoreLayout> shopId,
    SpokenLanguage language,
  ) async {
    final from = await _lists.openWith(itemId);
    final item = from.items.firstWhere((candidate) => candidate.id == itemId);
    final found = await _lists.openFor(shopId);
    // The list kept before any shop is offered to every shop without one:
    // the item still needs a list of its own there.
    final to = found == null || found.id == from.id ? _openList(shopId) : found;
    final shop = (await _layouts.findAll())
        .where((layout) => layout.id == shopId)
        .firstOrNull;
    final aisle = await _aisles.aisleOf(item.label, language, shop);
    await _lists.saveAll([
      from.remove(itemId),
      // The aisle the item had belongs to the shop it leaves.
      to.add(
        item.corrected(
          label: item.label,
          quantity: item.quantity,
          sectionId: aisle,
        ),
      ),
    ]);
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
