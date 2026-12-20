import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Jots down a note about an item, such as a brand or a size.
class NoteItem {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// Keeps [note] on [itemId]; a blank one clears it.
  Future<void> call(Id<ShoppingItem> itemId, String note) async {
    final list = await _lists.openWith(itemId);
    await _lists.save(list.note(itemId, note));
  }
}
