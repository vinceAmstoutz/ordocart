import 'package:meta/meta.dart';

import '../shared/id.dart';
import '../shopping/shopping_item.dart';
import 'list_name.dart';

/// Whether a list is still being shopped.
enum ListStatus {
  /// Still being added to and shopped.
  open,

  /// Finished. Nothing more goes on it.
  closed,
}

/// A shopping list: the aggregate that owns its items.
///
/// Items are reached through this list rather than handled separately, so the
/// rules about duplicates, closing and carrying over live in one place instead
/// of being re-implemented by every caller.
@immutable
class ShoppingList {
  ShoppingList._({
    required this.id,
    required this.name,
    required this.status,
    required List<ShoppingItem> items,
  }) : items = List<ShoppingItem>.unmodifiable(items);

  /// Opens a new, empty list.
  factory ShoppingList.opened({
    required Id<ShoppingList> id,
    required ListName name,
  }) =>
      ShoppingList._(
        id: id,
        name: name,
        status: ListStatus.open,
        items: const <ShoppingItem>[],
      );

  /// Identity.
  final Id<ShoppingList> id;

  /// What this list is called.
  final ListName name;

  /// Whether it is still being shopped.
  final ListStatus status;

  /// What is on it, in the order it was added.
  final List<ShoppingItem> items;

  /// Returns this list with [item] on it.
  ///
  /// An item whose label is already present has its quantity added to the
  /// existing line instead of producing a second line that reads the same in
  /// the aisle.
  /// A line measured in a different unit stays its own line: two litres of
  /// milk and five hundred grams of milk are different purchases, and merging
  /// them would need a conversion nobody supplied.
  ShoppingList add(ShoppingItem item) {
    final int existing = items.indexWhere(
      (ShoppingItem candidate) =>
          candidate.label == item.label &&
          candidate.quantity.unit == item.quantity.unit,
    );

    if (existing == -1) {
      return _with(<ShoppingItem>[...items, item]);
    }

    final List<ShoppingItem> merged = List<ShoppingItem>.of(items);
    merged[existing] = merged[existing].alsoWanting(item.quantity);
    return _with(merged);
  }

  /// Returns this list without the item identified by [itemId].
  ///
  /// Removal is for mistakes. Something the shop did not stock is marked, not
  /// removed, or it would be lost from the carry-over.
  ShoppingList remove(Id<ShoppingItem> itemId) => _with(
        items
            .where((ShoppingItem item) => item.id != itemId)
            .toList(growable: false),
      );

  ShoppingList _with(List<ShoppingItem> next) => ShoppingList._(
        id: id,
        name: name,
        status: status,
        items: next,
      );
}
