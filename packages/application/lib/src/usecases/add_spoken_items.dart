import 'package:domain/domain.dart';

import '../ports/clock.dart';
import '../ports/id_factory.dart';
import '../ports/section_memory.dart';
import '../ports/shopping_list_repository.dart';
import '../ports/store_layout_repository.dart';

/// Puts what was just said onto the list being shopped.
///
/// Opens a list if none is, so that talking to the app is enough to start a
/// trip: nothing has to be created first.
class AddSpokenItems {
  /// Creates the use case.
  const AddSpokenItems({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
    required SectionMemory memory,
    required Clock clock,
    required IdFactory ids,
    UtteranceParser parser = const UtteranceParser(),
  })  : _lists = lists,
        _layouts = layouts,
        _memory = memory,
        _clock = clock,
        _ids = ids,
        _parser = parser;

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;
  final Clock _clock;
  final IdFactory _ids;
  final UtteranceParser _parser;

  /// Adds everything understood from [utterance] and returns the list it
  /// landed on, or null when nothing was understood and no list was open.
  Future<ShoppingList?> call(Utterance utterance) async {
    final List<ParsedItem> spoken = _parser.parse(utterance);
    if (spoken.isEmpty) {
      return _lists.findOpen();
    }

    var list = await _lists.findOpen() ?? _openList();
    final StoreLayout? shop = await _layouts.findActive();

    for (final ParsedItem item in spoken) {
      list = list.add(
        ShoppingItem.pending(
          id: _ids.create<ShoppingItem>(),
          label: item.label,
          quantity: item.quantity,
          sectionId: await _sectionFor(item.label, shop),
        ),
      );
    }

    await _lists.save(list);
    return list;
  }

  /// The aisle this was last found in, when a shop is being walked and the
  /// shopper has filed it before. Unknown things stay unfiled and sort to the
  /// end of the walk rather than guessing an aisle.
  Future<Id<StoreSection>?> _sectionFor(ItemLabel label, StoreLayout? shop) async {
    if (shop == null) {
      return null;
    }
    return _memory.recall(label, shop.id);
  }

  ShoppingList _openList() {
    final DateTime now = _clock.now();
    return ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
    );
  }
}
