import 'package:domain/domain.dart';

/// Remembers which part of a shop a given thing was found in.
///
/// Kept per shop, so 'milk' can sit in different aisles in two supermarkets.
abstract interface class SectionMemory {
  /// The section [label] was last filed under in [layoutId], if any.
  Future<Id<StoreSection>?> recall(ItemLabel label, Id<StoreLayout> layoutId);

  /// Records that [label] belongs to [sectionId] in [layoutId].
  Future<void> remember(
    ItemLabel label,
    Id<StoreSection> sectionId,
    Id<StoreLayout> layoutId,
  );
}
