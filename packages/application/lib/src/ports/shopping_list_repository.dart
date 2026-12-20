import 'package:domain/domain.dart';

/// Stores and retrieves shopping lists.
abstract interface class ShoppingListRepository {
  /// Every list still being shopped: one per shop at most.
  Future<List<ShoppingList>> findOpen();

  /// Every list, newest first.
  Future<List<ShoppingList>> findAll();

  /// Stores [list], replacing any earlier version of it.
  Future<void> save(ShoppingList list);

  /// Stores every list in [lists] together: all of them, or none if one
  /// cannot be stored.
  Future<void> saveAll(List<ShoppingList> lists);

  /// Deletes the list [discarded] and stores [keeping], together: both, or
  /// neither if one cannot be done.
  Future<void> discard(
    Id<ShoppingList> discarded, {
    required ShoppingList keeping,
  });
}
