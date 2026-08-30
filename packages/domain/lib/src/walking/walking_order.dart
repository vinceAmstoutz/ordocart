import 'package:meta/meta.dart';

import '../shopping/shopping_item.dart';
import '../store/store_layout.dart';

/// Arranges a list into the order a shopper walks one shop.
@immutable
class WalkingOrder {
  /// Creates a walking order for [layout].
  const WalkingOrder(this.layout);

  /// The layout that defines the walk.
  final StoreLayout layout;

  /// Returns [items] in the order their sections are passed.
  List<ShoppingItem> sort(List<ShoppingItem> items) {
    final List<ShoppingItem> ordered = List<ShoppingItem>.of(items)
      ..sort((ShoppingItem a, ShoppingItem b) {
        final int left = _rank(a);
        final int right = _rank(b);
        return left.compareTo(right);
      });
    return List<ShoppingItem>.unmodifiable(ordered);
  }

  int _rank(ShoppingItem item) {
    final int? position =
        item.sectionId == null ? null : layout.positionOf(item.sectionId!);
    return position ?? layout.sections.length;
  }
}
