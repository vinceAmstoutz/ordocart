import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:domain/domain.dart';

/// The trips already finished, to look back on or shop again.
class PastLists {
  /// Creates the use case against [_lists].
  const new({required this._lists});

  final ShoppingListRepository _lists;

  /// The finished lists, in the order the store keeps them: newest first.
  Future<List<ShoppingList>> call() async => [
    for (final list in await _lists.findAll())
      if (list.status == ListStatus.closed) list,
  ];
}
