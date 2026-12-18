import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:domain/domain.dart';

/// Files what was listed before the shop had its aisle: tomatoes said
/// before "fruit and vegetables" was added find it once it is.
class FileUnfiledItems {
  /// Creates the use case.
  new({
    required this._lists,
    required this._layouts,
    required SectionMemory memory,
    required ProductCatalogue catalogue,
  }) : _aisles = AisleFinder(memory: memory, catalogue: catalogue);

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final AisleFinder _aisles;

  /// Files each unfiled item of the list being shopped under the aisle the
  /// shop now has for it, reading names in [language].
  Future<void> call(SpokenLanguage language) async {
    final shop = await _layouts.findActive();
    if (shop == null) {
      return;
    }
    final list = await _lists.openFor(shop.id);
    if (list == null) {
      return;
    }
    var filed = list;
    for (final item in list.items) {
      // An item filed under an aisle since taken off the shop waits for it
      // like one never filed.
      if (item.sectionId case final section?
          when shop.positionOf(section) != null) {
        continue;
      }
      final aisle = await _aisles.aisleOf(item.label, language, shop);
      if (aisle != null) filed = filed.fileUnder(item.id, aisle);
    }
    await _lists.save(filed);
  }
}
