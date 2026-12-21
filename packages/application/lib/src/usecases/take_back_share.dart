import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/add_shared_text.dart';
import 'package:domain/domain.dart';

/// Undoes a share: the list is as it was before it.
class TakeBackShare {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Takes what [addition] put on its list off it again, and gives the
  /// lines it added to their quantity back, unless that trip is over: a
  /// finished list is left as it was bought. A list the share opened goes
  /// with it, unless something else went on it since.
  Future<void> call(SharedAddition addition) async {
    for (final list in await _lists.findOpen()) {
      if (list.id != addition.listId) continue;
      final before = addition.merged.fold<ShoppingList>(
        addition.added.fold<ShoppingList>(list, (list, id) => list.remove(id)),
        _restored,
      );
      if (addition.opened && before.items.isEmpty) {
        await _lists.discard(list.id);
      } else {
        await _lists.save(before);
      }
    }
  }

  /// Returns [list] with [line] as it was before the share, in its place,
  /// unless it has been removed since.
  ShoppingList _restored(ShoppingList list, ShoppingItem line) {
    final at = list.items.indexWhere((item) => item.id == line.id);
    if (at < 0) return list;
    return list.remove(line.id).putBack(line, at: at);
  }
}
