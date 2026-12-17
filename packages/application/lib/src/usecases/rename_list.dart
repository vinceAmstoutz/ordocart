import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Gives the open list the name the shopper chose.
class RenameList {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Renames the open list to [name].
  Future<void> call(CustomListName name) async {
    final list = await _lists.findOpen();
    if (list == null) {
      throw const NoListBeingShopped();
    }

    await _lists.save(list.renamed(name));
  }
}
