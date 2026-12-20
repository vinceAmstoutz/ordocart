import 'dart:math' as math;

import 'package:domain/src/list/list_name.dart';
import 'package:domain/src/shared/id.dart';
import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/shopping/quantity.dart';
import 'package:domain/src/shopping/shopping_item.dart';
import 'package:domain/src/store/store_layout.dart';
import 'package:domain/src/store/store_section.dart';
import 'package:meta/meta.dart';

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
  /// Rebuilds a list exactly as it was stored, whatever its state.
  new restored({
    required this.id,
    required this.name,
    required this.status,
    required List<ShoppingItem> items,
    this.shopId,
  }) : items = List<ShoppingItem>.unmodifiable(items);

  /// Opens a new, empty list, for walking [shopId] when one is given.
  factory opened({
    required Id<ShoppingList> id,
    required ListName name,
    Id<StoreLayout>? shopId,
  }) => ShoppingList.restored(
    id: id,
    name: name,
    status: ListStatus.open,
    items: const <ShoppingItem>[],
    shopId: shopId,
  );

  /// Identity.
  final Id<ShoppingList> id;

  /// What this list is called.
  final ListName name;

  /// Whether it is still being shopped.
  final ListStatus status;

  /// What is on it, in the order it was added.
  final List<ShoppingItem> items;

  /// The shop it is walked in, or null for a list tied to no shop.
  final Id<StoreLayout>? shopId;

  /// Returns this list with [item] on it.
  ///
  /// An item whose label is already present has its quantity added to the
  /// existing line instead of producing a second line that reads the same in
  /// the aisle. Only a line still to be found takes it: one already in the
  /// basket was bought, and what is asked again is a new need.
  /// A line measured in a different unit stays its own line: two litres of
  /// milk and five hundred grams of milk are different purchases, and merging
  /// them would need a conversion nobody supplied.
  ShoppingList add(ShoppingItem item) {
    if (status == ListStatus.closed) {
      throw ListAlreadyClosed(id);
    }

    final existing = items.indexWhere(
      (candidate) =>
          candidate.status == ItemStatus.pending &&
          candidate.label.namesSameAs(item.label) &&
          candidate.quantity.unit == item.quantity.unit,
    );

    if (existing == -1) {
      return _with(<ShoppingItem>[...items, item]);
    }

    final merged = List<ShoppingItem>.of(items);
    merged[existing] = merged[existing].alsoWanting(item.quantity);
    return _with(merged);
  }

  /// Returns this list without the item identified by [itemId].
  ///
  /// Removal is for mistakes. Something the shop did not stock is marked, not
  /// removed, or it would be lost from the carry-over.
  ShoppingList remove(Id<ShoppingItem> itemId) =>
      _with(items.where((item) => item.id != itemId).toList(growable: false));

  /// Returns this list with [item], removed by mistake, back at position [at].
  ///
  /// Other lines may have gone since, so a position past the end puts it last.
  ShoppingList putBack(ShoppingItem item, {required int at}) => _with(
    List<ShoppingItem>.of(items)..insert(math.min(at, items.length), item),
  );

  /// Returns this list with the item identified by [itemId] in the basket.
  ShoppingList pickUp(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (item) => item.pickedUp());

  /// Returns this list with [itemId] flagged as not stocked today.
  ShoppingList markNotStocked(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (item) => item.notStocked());

  /// Returns this list with [itemId] back among those still to be found.
  ShoppingList reconsider(Id<ShoppingItem> itemId) =>
      _mapItem(itemId, (item) => item.reconsidered());

  /// Returns this list with [note] jotted down about [itemId].
  ShoppingList note(Id<ShoppingItem> itemId, String note) =>
      _mapItem(itemId, (item) => item.noted(note));

  /// Returns this list with [itemId] filed under [sectionId].
  ShoppingList fileUnder(Id<ShoppingItem> itemId, Id<StoreSection> sectionId) =>
      _mapItem(itemId, (item) => item.filedUnder(sectionId));

  /// Returns this list with [itemId] corrected to [label], [quantity] wanted,
  /// found in [sectionId].
  ShoppingList correct(
    Id<ShoppingItem> itemId, {
    required ItemLabel label,
    required Quantity quantity,
    required Id<StoreSection>? sectionId,
  }) => _mapItem(
    itemId,
    (item) =>
        item.corrected(label: label, quantity: quantity, sectionId: sectionId),
  );

  /// Returns this list under [newName].
  ShoppingList renamed(ListName newName) => _copy(name: newName);

  /// Returns this list, now walked in [shop].
  ShoppingList walkedIn(Id<StoreLayout> shop) => _copy(shopId: shop);

  /// Returns this list, tied to no shop.
  ShoppingList withoutShop() =>
      ShoppingList.restored(id: id, name: name, status: status, items: items);

  ShoppingList _mapItem(
    Id<ShoppingItem> itemId,
    ShoppingItem Function(ShoppingItem item) change,
  ) {
    final index = items.indexWhere((item) => item.id == itemId);
    if (index == -1) {
      throw ItemNotOnList(id, itemId);
    }

    final next = List<ShoppingItem>.of(items);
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
    list: _copy(status: ListStatus.closed),
    notStocked: items
        .where((item) => item.status == ItemStatus.unavailable)
        .toList(growable: false),
  );

  ShoppingList _with(List<ShoppingItem> next) => _copy(items: next);

  ShoppingList _copy({
    ListName? name,
    ListStatus? status,
    List<ShoppingItem>? items,
    Id<StoreLayout>? shopId,
  }) => ShoppingList.restored(
    id: id,
    name: name ?? this.name,
    status: status ?? this.status,
    items: items ?? this.items,
    shopId: shopId ?? this.shopId,
  );
}

/// The outcome of closing a list.
@immutable
class ListClosure {
  /// Creates the outcome.
  const new({required this.list, required this.notStocked});

  /// The list, now closed.
  final ShoppingList list;

  /// What the shop did not have, for the next list to start from.
  final List<ShoppingItem> notStocked;
}

/// Raised when a closed list is asked to take another item.
class ListAlreadyClosed implements Exception {
  /// Creates the failure.
  const new(this.listId);

  /// The list that is already closed.
  final Id<ShoppingList> listId;
}

/// Raised when a list is asked to change an item it does not have.
class ItemNotOnList implements Exception {
  /// Creates the failure.
  const new(this.listId, this.itemId);

  /// The list asked.
  final Id<ShoppingList> listId;

  /// The item it does not have.
  final Id<ShoppingItem> itemId;
}
