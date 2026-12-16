import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Corrects an item on the open list to what the shopper typed instead.
class CorrectItem {
  /// Creates the use case against [_lists].
  const new({required this._lists, this._parser = const UtteranceParser()});

  final ShoppingListRepository _lists;
  final UtteranceParser _parser;

  /// Makes [itemId] what [correction] says, and returns the list as it now
  /// stands.
  Future<ShoppingList> call(
    Id<ShoppingItem> itemId,
    Utterance correction,
  ) async {
    final list = await _lists.findOpen();
    if (list == null) {
      throw const NoListBeingShopped();
    }

    final corrected = _parser.parse(correction).firstOrNull;
    if (corrected == null) return list;

    final changed = list.correct(
      itemId,
      label: corrected.label,
      quantity: corrected.quantity,
    );
    await _lists.save(changed);
    return changed;
  }
}
