import 'package:meta/meta.dart';

import '../shopping/item_label.dart';
import '../shopping/quantity.dart';

/// One thing to buy, as understood from an utterance.
///
/// Not a [ShoppingItem]: it has no identity yet, and no section. Parsing
/// decides what was said; the list decides what that becomes.
@immutable
class ParsedItem {
  /// Creates a parsed item.
  const ParsedItem({required this.label, required this.quantity});

  /// What was asked for.
  final ItemLabel label;

  /// How much of it.
  final Quantity quantity;

  @override
  bool operator ==(Object other) =>
      other is ParsedItem &&
      other.label == label &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(label, quantity);

  @override
  String toString() => '$quantity $label';
}
