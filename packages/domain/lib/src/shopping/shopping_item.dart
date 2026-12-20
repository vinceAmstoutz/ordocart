import 'package:domain/src/shared/id.dart';
import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/shopping/quantity.dart';
import 'package:domain/src/store/store_section.dart';
import 'package:meta/meta.dart';

/// Where an item has got to during a shopping trip.
enum ItemStatus {
  /// Still to be found.
  pending,

  /// In the basket.
  inBasket,

  /// The shop did not have it today.
  unavailable,
}

/// One line on a shopping list.
@immutable
class ShoppingItem {
  /// Creates an item that has still to be found.
  factory pending({
    required Id<ShoppingItem> id,
    required ItemLabel label,
    Quantity quantity = Quantity.single,
    Id<StoreSection>? sectionId,
  }) => ShoppingItem.restored(
    id: id,
    label: label,
    quantity: quantity,
    status: ItemStatus.pending,
    sectionId: sectionId,
  );

  /// Rebuilds an item exactly as it was stored, whatever its state.
  const new restored({
    required this.id,
    required this.label,
    required this.quantity,
    required this.status,
    required this.sectionId,
    this.note,
  });

  /// Identity.
  final Id<ShoppingItem> id;

  /// What to buy.
  final ItemLabel label;

  /// How much of it.
  final Quantity quantity;

  /// Where it has got to.
  final ItemStatus status;

  /// Which part of the shop it is found in, once that is known.
  final Id<StoreSection>? sectionId;

  /// What the shopper jotted down about it, such as a brand or a size.
  final String? note;

  /// Returns this item filed under [sectionId].
  ShoppingItem filedUnder(Id<StoreSection> sectionId) => ShoppingItem.restored(
    id: id,
    label: label,
    quantity: quantity,
    status: status,
    sectionId: sectionId,
    note: note,
  );

  /// Returns this item marked as being in the basket.
  ShoppingItem pickedUp() => _withStatus(ItemStatus.inBasket);

  /// Returns this item marked as not stocked by the shop today.
  ShoppingItem notStocked() => _withStatus(ItemStatus.unavailable);

  /// Returns this item back among those still to be found.
  ///
  /// Marking something unavailable in one aisle and finding it two aisles
  /// later is ordinary, so the decision has to be reversible.
  ShoppingItem reconsidered() => _withStatus(ItemStatus.pending);

  /// Returns this item wanting [extra] more of the same thing.
  ShoppingItem alsoWanting(Quantity extra) => ShoppingItem.restored(
    id: id,
    label: label,
    quantity: quantity.plus(extra),
    status: status,
    sectionId: sectionId,
    note: note,
  );

  /// Returns this item corrected to [label], with [quantity] wanted, found
  /// in [sectionId].
  ShoppingItem corrected({
    required ItemLabel label,
    required Quantity quantity,
    required Id<StoreSection>? sectionId,
  }) => ShoppingItem.restored(
    id: id,
    label: label,
    quantity: quantity,
    status: status,
    sectionId: sectionId,
    note: note,
  );

  /// Returns this item with [note] jotted down about it, or with no note
  /// when [note] is blank.
  ShoppingItem noted(String note) {
    final trimmed = note.trim();
    return ShoppingItem.restored(
      id: id,
      label: label,
      quantity: quantity,
      status: status,
      sectionId: sectionId,
      note: trimmed.isEmpty ? null : trimmed,
    );
  }

  ShoppingItem _withStatus(ItemStatus next) => ShoppingItem.restored(
    id: id,
    label: label,
    quantity: quantity,
    status: next,
    sectionId: sectionId,
    note: note,
  );
}
