import 'dart:math';

import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/add_spoken_items.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What a share put on a list, kept so the shopper can undo it.
@immutable
final class SharedAddition {
  /// Records that the share put the lines [added] on the list [listId] and
  /// added to the quantity of the lines [merged], given as they were before;
  /// [opened] tells whether the share opened that list.
  const new({
    required this.listId,
    required this.added,
    required this.merged,
    required this.opened,
  });

  /// The list the share went on.
  final Id<ShoppingList> listId;

  /// The lines the share put on the list.
  final List<Id<ShoppingItem>> added;

  /// The lines already on the list whose quantity the share added to, as
  /// they were before it.
  final List<ShoppingItem> merged;

  /// Whether the share opened the list, none being open before it.
  final bool opened;

  /// How many lines the share put on the list or added to.
  int get count => added.length + merged.length;
}

/// Puts on the list what another app shares as text, one thing per line.
///
/// Shared text is only ever added: a note that reads "remove the milk" is
/// not an order.
class AddSharedText {
  /// Creates the use case, adding through [_add].
  const new({required this._lists, required this._layouts, required this._add});

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final AddSpokenItems _add;

  /// How much of a shared text is read, in characters: a list is far
  /// shorter, and a whole book shared by mistake must not be listed.
  static const int _sharedCharacters = 4000;

  /// How many things of a shared text are put on the list at most.
  static const int _sharedThings = 100;

  /// Puts on the list what [text] names, read in [language], and returns
  /// what changed, or null when nothing did.
  Future<SharedAddition?> call(String text, SpokenLanguage language) async {
    final read = text.substring(0, min(text.length, _sharedCharacters));
    final things = SharedList.of(read).items.take(_sharedThings);
    final shop = await _layouts.findActive();
    final open = await _lists.openFor(shop?.id);
    final before = <Id<ShoppingItem>, ShoppingItem>{
      for (final item in open?.items ?? const <ShoppingItem>[]) item.id: item,
    };
    final after = await _add(
      Utterance(text: things.join(', '), language: language),
    );
    if (after == null) return null;
    final addition = SharedAddition(
      listId: after.id,
      added: [
        for (final item in after.items)
          if (!before.containsKey(item.id)) item.id,
      ],
      merged: [
        for (final item in after.items)
          if (before[item.id] case final was?
              when was.quantity != item.quantity)
            was,
      ],
      opened: open == null,
    );
    return addition.count == 0 ? null : addition;
  }
}
