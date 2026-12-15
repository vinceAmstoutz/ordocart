import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';

/// Moves one aisle to another point in the walk.
class MoveSection {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Moves [sectionId] within [layoutId] to position [to].
  Future<StoreLayout> call(
    Id<StoreLayout> layoutId,
    Id<StoreSection> sectionId, {
    required int to,
  }) async {
    final shop = await _layouts.shop(layoutId);

    final moved = shop.moveSection(sectionId, to: to);
    await _layouts.save(moved);
    return moved;
  }
}
