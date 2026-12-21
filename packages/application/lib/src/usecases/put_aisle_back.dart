import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/take_aisle_off.dart';

/// Undoes taking an aisle off: it is back, with the same identity, so what
/// the shop remembers finding there is found there again.
class PutAisleBack {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Puts the aisle [removal] took off back where it was walked, unless its
  /// shop is gone since.
  Future<void> call(AisleRemoval removal) async {
    for (final shop in await _layouts.findAll()) {
      if (shop.id == removal.layoutId) {
        await _layouts.save(
          shop
              .withSection(removal.section)
              .moveSection(removal.section.id, to: removal.position),
        );
      }
    }
  }
}
