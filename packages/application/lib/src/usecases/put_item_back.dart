import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/remove_item.dart';

/// Undoes a removal: the item goes back where it was.
class PutItemBack {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Puts the item [removal] took off back on its list, unless that trip is
  /// over: a finished list takes nothing more.
  Future<void> call(Removal removal) async {
    for (final list in await _lists.findOpen()) {
      if (list.id == removal.listId) {
        await _lists.save(list.putBack(removal.item, at: removal.position));
      }
    }
  }
}
