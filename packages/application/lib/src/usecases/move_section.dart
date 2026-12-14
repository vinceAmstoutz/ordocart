import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Raised when a shop is asked for and there is no such shop.
class NoSuchShop implements Exception {
  /// Creates the failure.
  const new(this.layoutId);

  /// The shop that does not exist.
  final Id<StoreLayout> layoutId;
}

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
    final all = await _layouts.findAll();
    final shop = all.firstWhere(
      (candidate) => candidate.id == layoutId,
      orElse: () => throw NoSuchShop(layoutId),
    );

    final moved = shop.moveSection(sectionId, to: to);
    await _layouts.save(moved);
    return moved;
  }
}
