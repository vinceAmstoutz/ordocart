import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:domain/domain.dart';

/// Offers again what past lists held, so a weekly shop is a few taps.
class SuggestItems {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// As many as fit in a glance: a long row is skipped, not read.
  static const int _shown = 8;

  /// What to suggest for the list [open], or for a new one when null: most
  /// bought first.
  Future<List<ItemLabel>> call(ShoppingList? open) async {
    // Keyed without capitals: "Milk" said first in a sentence is still milk.
    final times = <String, int>{};
    final labels = <String, ItemLabel>{};
    // Only finished trips: what another shop's list holds is still wanted
    // there, not here.
    final past = (await _lists.findAll()).where(
      (list) => list.status == ListStatus.closed,
    );
    for (final list in past) {
      for (final item in list.items) {
        final key = _key(item.label);
        times.update(key, (n) => n + 1, ifAbsent: () => 1);
        labels.putIfAbsent(key, () => item.label);
      }
    }
    final listed = {...?open?.items.map((item) => _key(item.label))};
    final ranked = times.keys.where((key) => !listed.contains(key)).toList()
      ..sort((a, b) => times[b]!.compareTo(times[a]!));
    return [for (final key in ranked.take(_shown)) labels[key]!];
  }

  static String _key(ItemLabel label) => label.value.toLowerCase();
}
