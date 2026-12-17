import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Corrects an item on the open list to what the shopper typed instead, and
/// files it where what it now is can be found. Each other product the
/// correction names lands on its own line.
class CorrectItem {
  /// Creates the use case.
  new({
    required this._lists,
    required this._layouts,
    required this._ids,
    required SectionMemory memory,
    required ProductCatalogue catalogue,
  }) : _parser = UtteranceParser(catalogue: catalogue),
       _aisles = AisleFinder(memory: memory, catalogue: catalogue);

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final IdFactory _ids;
  final UtteranceParser _parser;
  final AisleFinder _aisles;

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

    final named = _parser.parse(correction);
    if (named.isEmpty) return list;

    final shop = await _layouts.findActive();
    Future<Id<StoreSection>?> aisleOf(ParsedItem item) =>
        _aisles.aisleOf(item.label, correction.language, shop);

    var changed = list.correct(
      itemId,
      label: named.first.label,
      quantity: named.first.quantity,
      sectionId: await aisleOf(named.first),
    );
    for (final other in named.skip(1)) {
      changed = changed.add(
        ShoppingItem.pending(
          id: _ids.create<ShoppingItem>(),
          label: other.label,
          quantity: other.quantity,
          sectionId: await aisleOf(other),
        ),
      );
    }
    await _lists.save(changed);
    return changed;
  }
}
