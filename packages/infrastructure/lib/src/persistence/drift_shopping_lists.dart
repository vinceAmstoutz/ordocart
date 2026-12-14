import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// Shopping lists kept in the local SQLite store.
final class DriftShoppingLists implements ShoppingListRepository {
  /// Creates the repository over [_database].
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<ShoppingList?> findOpen() async {
    final query = _database.select(_database.shoppingLists)
      ..where((list) => list.status.equals(ListStatus.open.name));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toList(row);
  }

  @override
  Future<List<ShoppingList>> findAll() async => const <ShoppingList>[];

  @override
  Future<void> save(ShoppingList list) => _database
      .into(_database.shoppingLists)
      .insertOnConflictUpdate(_toRow(list));

  ShoppingListsCompanion _toRow(ShoppingList list) {
    final name = list.name;
    return ShoppingListsCompanion.insert(
      id: list.id.value,
      status: list.status.name,
      periodMonth: Value(name is PeriodListName ? name.month : null),
      periodYear: Value(name is PeriodListName ? name.year : null),
      customName: Value(name is CustomListName ? name.value : null),
    );
  }

  ShoppingList _toList(ShoppingListRow row) => ShoppingList.restored(
    id: Id<ShoppingList>(row.id),
    name: _toName(row),
    status: ListStatus.values.byName(row.status),
    items: const <ShoppingItem>[],
  );

  /// A row carries either a custom name or a month and year; save() never
  /// writes one without the other.
  ListName _toName(ShoppingListRow row) => switch (row.customName) {
    final String custom => CustomListName(custom),
    null => PeriodListName(month: row.periodMonth!, year: row.periodYear!),
  };
}
