import 'package:domain/domain.dart';

/// Stores and retrieves shopping lists.
abstract interface class ShoppingListRepository {
  /// The list currently being shopped, or null when none is open.
  Future<ShoppingList?> findOpen();

  /// Every list, newest first.
  Future<List<ShoppingList>> findAll();

  /// Stores [list], replacing any earlier version of it.
  Future<void> save(ShoppingList list);
}
