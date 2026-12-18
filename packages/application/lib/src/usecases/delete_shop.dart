import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Forgets a shop and its aisles, keeping its lists tied to no shop.
///
/// When the shop being walked goes, another one that is left is walked.
///
/// The lists stay so nothing the shopper wrote down is lost: the open one is
/// picked up by the next shop walked, as any list tied to no shop is.
class DeleteShop {
  /// Creates the use case.
  const new({required this._layouts, required this._lists});

  final StoreLayoutRepository _layouts;
  final ShoppingListRepository _lists;

  /// Forgets the shop [layoutId].
  Future<void> call(Id<StoreLayout> layoutId) async {
    final lists = await _lists.findAll();
    await _lists.saveAll(<ShoppingList>[
      for (final list in lists)
        if (list.shopId == layoutId) list.withoutShop(),
    ]);
    await _layouts.remove(layoutId);
    await _walkAShopLeft();
  }

  /// Walks another shop when the one being walked was the one deleted, so the
  /// shopper is never left without one while some remain.
  Future<void> _walkAShopLeft() async {
    if (await _layouts.findActive() != null) return;
    final left = await _layouts.findAll();
    if (left.isNotEmpty) await _layouts.activate(left.first.id);
  }
}
