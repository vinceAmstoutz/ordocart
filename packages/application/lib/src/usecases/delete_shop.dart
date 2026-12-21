import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Forgets a shop and its aisles, keeping its lists tied to no shop.
///
/// When the shop being walked goes, another one that is left is walked.
///
/// The lists stay so nothing the shopper wrote down is lost. The open one
/// joins the open list of the shop walked next, when that shop has one: a
/// shop is shown one list, so it would be out of sight. Otherwise it is
/// picked up by the next shop walked, as any list tied to no shop is.
class DeleteShop {
  /// Creates the use case.
  const new({required this._layouts, required this._lists});

  final StoreLayoutRepository _layouts;
  final ShoppingListRepository _lists;

  /// Forgets the shop [layoutId].
  Future<void> call(Id<StoreLayout> layoutId) async {
    final next = await _walkedNext(layoutId);
    final open = await _lists.findOpen();
    final joining = open.where((list) => list.shopId == next).firstOrNull;
    final lists = await _lists.findAll();
    await _lists.saveAll(<ShoppingList>[
      for (final list in lists)
        if (list.shopId == layoutId &&
            (joining == null || list.status == ListStatus.closed))
          list.withoutShop(),
    ]);
    final orphan = open.where((list) => list.shopId == layoutId).firstOrNull;
    if (orphan != null && joining != null) {
      await _lists.discard(
        orphan.id,
        keeping: orphan.items.fold<ShoppingList>(
          joining,
          (list, item) => list.add(item),
        ),
      );
    }
    await _layouts.remove(layoutId);
    await _walkAShopLeft();
  }

  /// The shop walked once [layoutId] is gone, if any is left.
  Future<Id<StoreLayout>?> _walkedNext(Id<StoreLayout> layoutId) async {
    final walked = await _layouts.findActive();
    if (walked != null && walked.id != layoutId) return walked.id;
    return (await _layouts.findAll())
        .where((shop) => shop.id != layoutId)
        .firstOrNull
        ?.id;
  }

  /// Walks another shop when the one being walked was the one deleted, so the
  /// shopper is never left without one while some remain.
  Future<void> _walkAShopLeft() async {
    if (await _layouts.findActive() != null) return;
    final left = await _layouts.findAll();
    if (left.isNotEmpty) await _layouts.activate(left.first.id);
  }
}
