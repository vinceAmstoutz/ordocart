import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:application/src/usecases/take_aisle_off.dart';
import 'package:domain/domain.dart';

/// Undoes taking an aisle off: it is back, with the same identity, so what
/// the shop remembers finding there is found there again, and what was filed
/// under it is again.
class PutAisleBack {
  /// Creates the use case.
  const new({required this._layouts, required this._lists});

  final StoreLayoutRepository _layouts;
  final ShoppingListRepository _lists;

  /// Puts the aisle [removal] took off back where it was walked, unless its
  /// shop is gone since, and files under it again what was filed there and
  /// is still on the list.
  Future<void> call(AisleRemoval removal) async {
    for (final shop in await _layouts.findAll()) {
      if (shop.id == removal.layoutId) {
        await _layouts.save(
          shop
              .withSection(removal.section)
              .moveSection(removal.section.id, to: removal.position),
        );
        await _refile(removal);
      }
    }
  }

  Future<void> _refile(AisleRemoval removal) async {
    final list = await _lists.openFor(removal.layoutId);
    if (list == null) return;
    final onList = {for (final item in list.items) item.id};
    await _lists.save(
      removal.filed
          .where(onList.contains)
          .fold<ShoppingList>(
            list,
            (list, id) => list.fileUnder(id, removal.section.id),
          ),
    );
  }
}
