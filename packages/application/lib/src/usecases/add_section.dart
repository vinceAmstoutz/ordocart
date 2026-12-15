import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';

/// Adds an aisle the shop has, walked last until the shopper moves it.
class AddSection {
  /// Creates the use case.
  const new({required this._layouts, required this._ids});

  final StoreLayoutRepository _layouts;
  final IdFactory _ids;

  /// Adds an aisle called [name] to [layoutId], or one of the usual aisles
  /// when it is [seededFrom] one.
  Future<StoreLayout> call(
    Id<StoreLayout> layoutId,
    SectionName name, {
    SeededSection? seededFrom,
  }) async {
    final shop = await _layouts.shop(layoutId);

    final extended = shop.withSection(
      StoreSection(
        id: _ids.create<StoreSection>(),
        name: name,
        seededFrom: seededFrom,
      ),
    );
    await _layouts.save(extended);
    return extended;
  }
}
