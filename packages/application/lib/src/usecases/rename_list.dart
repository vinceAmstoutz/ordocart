import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Gives the open list the name the shopper chose.
class RenameList {
  /// Creates the use case against [_lists].
  const new({required this._lists, required this._layouts});

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;

  /// Renames the open list to [name].
  Future<void> call(CustomListName name) async {
    final shop = await _layouts.findActive();
    final list = await _lists.openFor(shop?.id);
    if (list == null) {
      throw const NoListBeingShopped();
    }

    await _lists.save(list.renamed(name));
  }
}
