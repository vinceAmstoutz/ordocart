import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';

/// Takes away an aisle the shop does not have.
class RemoveSection {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Removes [sectionId] from [layoutId].
  Future<StoreLayout> call(
    Id<StoreLayout> layoutId,
    Id<StoreSection> sectionId,
  ) async {
    final trimmed = (await _layouts.shop(layoutId)).withoutSection(sectionId);
    await _layouts.save(trimmed);
    return trimmed;
  }
}
