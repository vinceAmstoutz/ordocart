import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/usecases/shop_lookup.dart';
import 'package:domain/domain.dart';

/// Copies a shop, aisles and walking order included, and walks the copy.
///
/// The copy gets aisles of its own, so changing one shop's map never changes
/// the other's.
class DuplicateShop {
  /// Creates the use case.
  const new({required this._layouts, required this._ids});

  final StoreLayoutRepository _layouts;
  final IdFactory _ids;

  /// Copies the shop [layoutId] under [name] and walks the copy.
  Future<void> call(Id<StoreLayout> layoutId, SectionName name) async {
    final original = await _layouts.shop(layoutId);
    final copy = StoreLayout(
      id: _ids.create<StoreLayout>(),
      name: name,
      sections: <StoreSection>[
        for (final StoreSection section in original.sections)
          StoreSection(
            id: _ids.create<StoreSection>(),
            name: section.name,
            seededFrom: section.seededFrom,
          ),
      ],
    );
    await _layouts.save(copy);
    await _layouts.activate(copy.id);
  }
}
