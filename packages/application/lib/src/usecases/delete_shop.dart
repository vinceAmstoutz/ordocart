import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Forgets a shop and its aisles.
class DeleteShop {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Forgets the shop [layoutId].
  Future<void> call(Id<StoreLayout> layoutId) => _layouts.remove(layoutId);
}
