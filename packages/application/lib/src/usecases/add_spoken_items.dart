import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/open_lists.dart';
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
    this._parser = const UtteranceParser(),
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;
  final Clock _clock;
  final IdFactory _ids;
  final UtteranceParser _parser;
  final ProductCatalogue _catalogue;

  /// Adds everything understood from [utterance] and returns the list it
  /// landed on, or null when nothing was understood and no list was open.
  Future<ShoppingList?> call(Utterance utterance) async {
    final shop = await _layouts.findActive();
    final open = await _lists.openFor(shop?.id);
    final spoken = _parser.parse(utterance);
    if (spoken.isEmpty) {
      return open;
    }

    var list = open ?? _openList(shop?.id);

    for (final item in spoken) {
      list = list.add(
        ShoppingItem.pending(
          id: _ids.create<ShoppingItem>(),
          label: item.label,
          quantity: item.quantity,
          sectionId: await _sectionFor(item.label, utterance.language, shop),
        ),
      );
    }

    await _lists.save(list);
    return list;
  }

  /// The aisle this was last found in, when a shop is being walked and the
  /// shopper has filed it before, else the shop's usual aisle for it. Unknown
  /// things stay unfiled and sort to the end of the walk.
  Future<Id<StoreSection>?> _sectionFor(
    ItemLabel label,
    SpokenLanguage language,
    StoreLayout? shop,
  ) async {
    if (shop == null) {
      return null;
    }
    return await _memory.recall(label, shop.id) ??
        _usualAisle(label, language, shop);
  }

  Id<StoreSection>? _usualAisle(
    ItemLabel label,
    SpokenLanguage language,
    StoreLayout shop,
  ) {
    final aisle = _catalogue.aisleOf(label, language);
    if (aisle == null) {
      return null;
    }
    for (final section in shop.sections) {
      if (section.seededFrom == aisle) {
        return section.id;
      }
    }
    return null;
  }

  ShoppingList _openList(Id<StoreLayout>? shopId) {
    final now = _clock.now();
    return ShoppingList.opened(
      id: _ids.create<ShoppingList>(),
      name: PeriodListName(month: now.month, year: now.year),
      shopId: shopId,
    );
  }
}
