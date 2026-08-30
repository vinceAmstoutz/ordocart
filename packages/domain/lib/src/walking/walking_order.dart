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
  ///
  /// Stable within a section: Dart's sort is not, so the original position is
  /// carried as a tie-breaker. Without it, two items in the same aisle would
  /// swap places between rebuilds for no reason a shopper could explain.
  List<ShoppingItem> sort(List<ShoppingItem> items) {
    final List<_Ranked> ranked = <_Ranked>[
      for (final (int index, ShoppingItem item) in items.indexed)
        _Ranked(item: item, section: _rank(item), added: index),
    ]..sort((_Ranked a, _Ranked b) {
        final int bySection = a.section.compareTo(b.section);
        return bySection != 0 ? bySection : a.added.compareTo(b.added);
      });

    return List<ShoppingItem>.unmodifiable(
      ranked.map((_Ranked entry) => entry.item),
    );
  }

  int _rank(ShoppingItem item) {
    final int? position =
        item.sectionId == null ? null : layout.positionOf(item.sectionId!);
    return position ?? layout.sections.length;
  }
}

@immutable
class _Ranked {
  const _Ranked({
    required this.item,
    required this.section,
    required this.added,
  });

  final ShoppingItem item;
  final int section;
  final int added;
}
