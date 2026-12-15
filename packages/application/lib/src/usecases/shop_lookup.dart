import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Raised when a shop is asked for and there is no such shop.
class NoSuchShop implements Exception {
  /// Creates the failure.
  const new(this.layoutId);

  /// The shop that does not exist.
  final Id<StoreLayout> layoutId;
}

/// Finds one shop among the stored layouts.
extension ShopLookup on StoreLayoutRepository {
  /// The shop [layoutId]; throws [NoSuchShop] when there is none.
  Future<StoreLayout> shop(Id<StoreLayout> layoutId) async {
    final all = await findAll();
    return all.firstWhere(
      (candidate) => candidate.id == layoutId,
      orElse: () => throw NoSuchShop(layoutId),
    );
  }
}
