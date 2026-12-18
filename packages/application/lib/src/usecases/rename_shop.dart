import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';

/// Gives a shop another name.
class RenameShop {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Calls the shop [layoutId] [name] from now on.
  Future<void> call(Id<StoreLayout> layoutId, SectionName name) async {
    final shop = await _layouts.shop(layoutId);
    await _layouts.save(shop.renamed(name));
  }
}
