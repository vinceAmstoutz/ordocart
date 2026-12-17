import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:domain/domain.dart';

/// Corrects an item on the open list to what the shopper typed instead, and
/// files it where what it now is can be found.
class CorrectItem {
  /// Creates the use case.
  new({
    required this._lists,
    required this._layouts,
    required SectionMemory memory,
    required ProductCatalogue catalogue,
    this._parser = const UtteranceParser(),
  }) : _aisles = AisleFinder(memory: memory, catalogue: catalogue);

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final AisleFinder _aisles;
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
      sectionId: await _aisles.aisleOf(
        corrected.label,
        correction.language,
        await _layouts.findActive(),
      ),
    );
    await _lists.save(changed);
    return changed;
  }
}
