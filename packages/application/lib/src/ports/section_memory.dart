import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// That a thing was found in an aisle of a shop.
@immutable
final class RememberedAisle {
  /// Records that [label] was found in [sectionId] of [layoutId].
  const new({
    required this.label,
    required this.sectionId,
    required this.layoutId,
  });

  /// The thing, written as remembered.
  final ItemLabel label;

  /// The aisle it was found in.
  final Id<StoreSection> sectionId;

  /// The shop the aisle is in.
  final Id<StoreLayout> layoutId;
}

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

  /// Every aisle remembered, in every shop.
  Future<List<RememberedAisle>> recallAll();
}
