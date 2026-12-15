import 'package:domain/domain.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Spells aisle names in the shopper's language.
extension SectionTitle on AppLocalizations {
  /// How [section] reads on screen: seeded aisles follow the app language,
  /// aisles the shopper named keep their name.
  String sectionTitle(StoreSection section) => switch (section.seededFrom) {
    final SeededSection seed => seededTitle(seed),
    null => section.name.value,
  };

  /// How the usual aisle [seed] reads in the shopper's language.
  String seededTitle(SeededSection seed) => switch (seed) {
    SeededSection.produce => sectionProduce,
    SeededSection.bakery => sectionBakery,
    SeededSection.butcher => sectionButcher,
    SeededSection.fishmonger => sectionFishmonger,
    SeededSection.dairy => sectionDairy,
    SeededSection.frozen => sectionFrozen,
    SeededSection.dryGoods => sectionDryGoods,
    SeededSection.drinks => sectionDrinks,
    SeededSection.household => sectionHousehold,
    SeededSection.hygiene => sectionHygiene,
    SeededSection.pets => sectionPets,
  };
}
