import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/add_spoken_items.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Does what the shopper says: adds what they name, unless they say to
/// remove it, "remove the milk", that they found it, "got the bread", or to
/// untick it, "untick the eggs".
class ObeySpokenCommand {
  /// Creates the use case; what is said without a command goes to [_add].
  const new({
    required this._lists,
    required this._layouts,
    required this._catalogue,
    required this._add,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final ProductCatalogue _catalogue;
  final AddSpokenItems _add;

  /// Acts on [said] against the list of the shop being walked.
  Future<void> call(Utterance said) async {
    final command = SpokenCommand.of(said);
    // A question about what is left reaches here only typed: it is listed.
    if (command.intent case SpokenIntent.add || SpokenIntent.readOut) {
      await _add(said);
      return;
    }
    final shop = await _layouts.findActive();
    // With no list open, there is nothing to remove or tick off.
    final open = await _lists.openFor(shop?.id);
    if (open == null) return;
    var list = open;
    final named = UtteranceParser(catalogue: _catalogue)
        .parse(command.utterance);
    for (final thing in named) {
      final lines = list.items.where(
        (item) => item.label.namesSameAs(thing.label),
      );
      // A thing listed again once bought is on the list twice: the line the
      // command makes sense for is the one meant. Something the list does
      // not have is nothing to act on.
      final match =
          lines
              .where((item) => _meantFor(command.intent, item.status))
              .firstOrNull ??
          lines.firstOrNull;
      if (match == null) continue;
      list = switch (command.intent) {
        SpokenIntent.remove => list.remove(match.id),
        SpokenIntent.reconsider => list.reconsider(match.id),
        _ => list.pickUp(match.id),
      };
    }
    await _lists.save(list);
  }

  /// Whether a line in [status] is one [intent] makes sense for: unticking
  /// is for what is no longer to find, the rest for what still is.
  static bool _meantFor(SpokenIntent intent, ItemStatus status) =>
      switch (intent) {
        SpokenIntent.reconsider => status != ItemStatus.pending,
        _ => status == ItemStatus.pending,
      };
}
