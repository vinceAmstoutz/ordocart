import 'package:domain/domain.dart';

/// Stores and retrieves the shop layouts.
abstract interface class StoreLayoutRepository {
  /// The layout of the shop currently being walked, or null when none is set.
  Future<StoreLayout?> findActive();

  /// Every layout the shopper has defined.
  Future<List<StoreLayout>> findAll();

  /// Stores [layout], replacing any earlier version of it.
  Future<void> save(StoreLayout layout);

  /// Makes [layoutId] the shop currently being walked.
  Future<void> activate(Id<StoreLayout> layoutId);

  /// Forgets the shop [layoutId] and its aisles.
  Future<void> remove(Id<StoreLayout> layoutId);
}
