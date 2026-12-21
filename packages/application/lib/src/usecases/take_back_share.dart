import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/add_shared_text.dart';
import 'package:domain/domain.dart';

/// Undoes a share: the list is as it was before it.
class TakeBackShare {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Takes what [addition] put on its list off it again.
  Future<void> call(SharedAddition addition) async {
    for (final list in await _lists.findOpen()) {
      if (list.id == addition.listId) {
        await _lists.save(
          addition.added.fold<ShoppingList>(
            list,
            (list, id) => list.remove(id),
          ),
        );
      }
    }
  }
}
