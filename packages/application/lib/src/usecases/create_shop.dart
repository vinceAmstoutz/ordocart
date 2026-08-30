import 'package:domain/domain.dart';

import '../ports/id_factory.dart';
import '../ports/store_layout_repository.dart';

/// Defines a shop, seeded with the aisles most supermarkets have.
///
/// Seeded rather than empty because a first run that asks the shopper to type
/// eleven aisle names before the feature does anything is a first run most
/// people abandon. Every seeded aisle can be renamed, reordered or deleted.
class CreateShop {
  /// Creates the use case.
  const CreateShop({
    required StoreLayoutRepository layouts,
    required IdFactory ids,
  })  : _layouts = layouts,
        _ids = ids;

  /// The order the seeded aisles are walked in: roughly the perimeter of a
  /// supermarket first, then the middle. It is a starting point, not a claim
  /// about any particular shop.
  static const List<SeededSection> walkingOrder = SeededSection.values;

  final StoreLayoutRepository _layouts;
  final IdFactory _ids;

  /// Creates a shop called [name].
  Future<StoreLayout> call(SectionName name) async {
    final StoreLayout shop = StoreLayout(
      id: _ids.create<StoreLayout>(),
      name: name,
      sections: <StoreSection>[
        for (final SeededSection seed in walkingOrder)
          StoreSection(
            id: _ids.create<StoreSection>(),
            name: SectionName(seed.name),
            seededFrom: seed,
          ),
      ],
    );

    await _layouts.save(shop);

    // The first shop defined becomes the one being walked; later ones do not
    // hijack a trip already in progress.
    if (await _layouts.findActive() == null) {
      await _layouts.activate(shop.id);
    }

    return shop;
  }
}
