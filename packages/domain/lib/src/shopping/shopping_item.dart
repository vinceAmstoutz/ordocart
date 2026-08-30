import 'package:meta/meta.dart';

import '../shared/id.dart';
import '../store/store_section.dart';
import 'item_label.dart';
import 'quantity.dart';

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
  const ShoppingItem._({
    required this.id,
    required this.label,
    required this.quantity,
    required this.status,
    required this.sectionId,
  });

  /// Creates an item that has still to be found.
  factory ShoppingItem.pending({
    required Id<ShoppingItem> id,
    required ItemLabel label,
    Quantity quantity = Quantity.single,
    Id<StoreSection>? sectionId,
  }) =>
      ShoppingItem._(
        id: id,
        label: label,
        quantity: quantity,
        status: ItemStatus.pending,
        sectionId: sectionId,
      );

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

  /// Returns this item filed under [sectionId].
  ShoppingItem filedUnder(Id<StoreSection> sectionId) => ShoppingItem._(
        id: id,
        label: label,
        quantity: quantity,
        status: status,
        sectionId: sectionId,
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
  ShoppingItem alsoWanting(Quantity extra) => ShoppingItem._(
        id: id,
        label: label,
        quantity: quantity.plus(extra),
        status: status,
        sectionId: sectionId,
      );

  ShoppingItem _withStatus(ItemStatus next) => ShoppingItem._(
        id: id,
        label: label,
        quantity: quantity,
        status: next,
        sectionId: sectionId,
      );
}
