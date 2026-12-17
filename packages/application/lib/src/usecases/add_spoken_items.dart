import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:domain/domain.dart';

/// Puts what was just said onto the list being shopped.
///
/// Opens a list if none is, so that talking to the app is enough to start a
/// trip: nothing has to be created first.
class AddSpokenItems {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._memory,
    required this._clock,
    required this._ids,
    required this._catalogue,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;
  final Clock _clock;
  final IdFactory _ids;
  final ProductCatalogue _catalogue;

  AisleFinder get _aisles =>
      AisleFinder(memory: _memory, catalogue: _catalogue);

  /// Adds everything understood from [utterance] and returns the list it
  /// landed on, or null when nothing was understood and no list was open.
  Future<ShoppingList?> call(Utterance utterance) async {
    // The catalogue that files products also tells apart those said in a row.
    final spoken = UtteranceParser(catalogue: _catalogue).parse(utterance);
    if (spoken.isEmpty) {
      return await _lists.findOpen();
    }

    var list = await _lists.findOpen() ?? _openList();
    final shop = await _layouts.findActive();

    for (final item in spoken) {
      list = list.add(
        ShoppingItem.pending(
          id: _ids.create<ShoppingItem>(),
          label: item.label,
          quantity: item.quantity,
          sectionId: await _aisles.aisleOf(
            item.label,
            utterance.language,
            shop,
          ),
        ),
      );
    }

    await _lists.save(list);
    return list;
  }

  ShoppingList _openList() {
    final now = _clock.now();
    return ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
    );
  }
}
