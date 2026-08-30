import 'package:meta/meta.dart';

import '../shared/id.dart';
import '../shopping/shopping_item.dart';
import '../store/store_section.dart';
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
    if (status == ListStatus.closed) {
      throw ListAlreadyClosed(id);
    }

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

  /// Returns this list with the item identified by [itemId] in the basket.
  ShoppingList pickUp(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (ShoppingItem item) => item.pickedUp());

  /// Returns this list with [itemId] flagged as not stocked today.
  ShoppingList markNotStocked(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (ShoppingItem item) => item.notStocked());

  /// Returns this list with [itemId] back among those still to be found.
  ShoppingList reconsider(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (ShoppingItem item) => item.reconsidered());

  /// Returns this list with [itemId] filed under [sectionId].
  ShoppingList fileUnder(
    Id<ShoppingItem> itemId,
    Id<StoreSection> sectionId,
  ) =>
      _mapItem(itemId, (ShoppingItem item) => item.filedUnder(sectionId));

  ShoppingList _mapItem(
    Id<ShoppingItem> itemId,
    ShoppingItem Function(ShoppingItem item) change,
  ) {
    final int index = items.indexWhere(
      (ShoppingItem item) => item.id == itemId,
    );
    if (index == -1) {
      throw ItemNotOnList(id, itemId);
    }

    final List<ShoppingItem> next = List<ShoppingItem>.of(items);
    next[index] = change(next[index]);
    return _with(next);
  }

  /// Finishes the trip.
  ///
  /// Returns the closed list together with what the shop did not stock, so the
  /// caller can seed the next list from it. The domain hands back the items
  /// rather than creating the next list itself: allocating identities is not
  /// its job.
  ListClosure close() => ListClosure(
        list: ShoppingList._(
          id: id,
          name: name,
          status: ListStatus.closed,
          items: items,
        ),
        notStocked: items
            .where((ShoppingItem item) => item.status == ItemStatus.unavailable)
            .toList(growable: false),
      );

  ShoppingList _with(List<ShoppingItem> next) => ShoppingList._(
        id: id,
        name: name,
        status: status,
        items: next,
      );
}

/// The outcome of closing a list.
@immutable
class ListClosure {
  /// Creates the outcome.
  const ListClosure({required this.list, required this.notStocked});

  /// The list, now closed.
  final ShoppingList list;

  /// What the shop did not have, for the next list to start from.
  final List<ShoppingItem> notStocked;
}

/// Raised when a closed list is asked to take another item.
class ListAlreadyClosed implements Exception {
  /// Creates the failure.
  const ListAlreadyClosed(this.listId);

  /// The list that is already closed.
  final Id<ShoppingList> listId;
}

/// Raised when a list is asked to change an item it does not have.
class ItemNotOnList implements Exception {
  /// Creates the failure.
  const ItemNotOnList(this.listId, this.itemId);

  /// The list asked.
  final Id<ShoppingList> listId;

  /// The item it does not have.
  final Id<ShoppingItem> itemId;
}
