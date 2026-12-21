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
  Future<List<ShoppingList>> findOpen() async {
    final query = _database.select(_database.shoppingLists)
      ..where((list) => list.status.equals(ListStatus.open.name));
    return <ShoppingList>[
      for (final row in await query.get()) _toList(row, await _itemsOf(row.id)),
    ];
  }

  @override
  Future<List<ShoppingList>> findAll() async {
    final query = _database.select(_database.shoppingLists)
      ..orderBy(<OrderClauseGenerator<ShoppingLists>>[
        (list) => OrderingTerm.desc(list.rowId),
      ]);
    final rows = await query.get();
    final items = await _itemsByList();
    return <ShoppingList>[
      for (final row in rows)
        _toList(row, items[row.id] ?? const <ShoppingItem>[]),
    ];
  }

  @override
  Future<void> save(ShoppingList list) => _database.transaction(() async {
    await _database
        .into(_database.shoppingLists)
        .insertOnConflictUpdate(_toRow(list));
    await (_database.delete(
      _database.shoppingItems,
    )..where((item) => item.listId.equals(list.id.value))).go();
    await _database.batch(
      (batch) =>
          batch.insertAll(_database.shoppingItems, <ShoppingItemsCompanion>[
            for (final (position, item) in list.items.indexed)
              _toItemRow(list.id, position, item),
          ]),
    );
  });

  @override
  Future<void> saveAll(List<ShoppingList> lists) =>
      _database.transaction(() async {
        for (final list in lists) {
          await save(list);
        }
      });

  @override
  Future<void> discard(Id<ShoppingList> discarded, {ShoppingList? keeping}) =>
      _database.transaction(() async {
        await (_database.delete(
          _database.shoppingItems,
        )..where((item) => item.listId.equals(discarded.value))).go();
        await (_database.delete(
          _database.shoppingLists,
        )..where((list) => list.id.equals(discarded.value))).go();
        if (keeping != null) await save(keeping);
      });

  Future<Map<String, List<ShoppingItem>>> _itemsByList() async {
    final query = _database.select(_database.shoppingItems)
      ..orderBy(<OrderClauseGenerator<ShoppingItems>>[
        (item) => OrderingTerm.asc(item.position),
      ]);
    final byList = <String, List<ShoppingItem>>{};
    for (final row in await query.get()) {
      (byList[row.listId] ??= <ShoppingItem>[]).add(_toItem(row));
    }
    return byList;
  }

  Future<List<ShoppingItem>> _itemsOf(String listId) async {
    final query = _database.select(_database.shoppingItems)
      ..where((item) => item.listId.equals(listId))
      ..orderBy(<OrderClauseGenerator<ShoppingItems>>[
        (item) => OrderingTerm.asc(item.position),
      ]);
    return (await query.get()).map(_toItem).toList(growable: false);
  }

  ShoppingItemsCompanion _toItemRow(
    Id<ShoppingList> listId,
    int position,
    ShoppingItem item,
  ) => ShoppingItemsCompanion.insert(
    id: item.id.value,
    listId: listId.value,
    position: position,
    label: item.label.value,
    amount: item.quantity.amount,
    unit: item.quantity.unit.name,
    status: item.status.name,
    sectionId: Value(item.sectionId?.value),
    note: Value(item.note),
  );

  ShoppingItem _toItem(ShoppingItemRow row) => ShoppingItem.restored(
    id: Id<ShoppingItem>(row.id),
    label: ItemLabel(row.label),
    quantity: Quantity(
      // An older app kept an amount too large to be a number: one.
      row.amount.isFinite ? row.amount : 1,
      // A unit written by a newer app is read as a count.
      MeasurementUnit.values.asNameMap()[row.unit] ?? MeasurementUnit.piece,
    ),
    // A state written by a newer app is read as still to find, rather than
    // losing the whole store to it.
    status: ItemStatus.values.asNameMap()[row.status] ?? ItemStatus.pending,
    sectionId: switch (row.sectionId) {
      final String section => Id<StoreSection>(section),
      null => null,
    },
    note: row.note,
  );

  ShoppingListsCompanion _toRow(ShoppingList list) {
    final name = list.name;
    return ShoppingListsCompanion.insert(
      id: list.id.value,
      status: list.status.name,
      periodMonth: Value(name is PeriodListName ? name.month : null),
      periodYear: Value(name is PeriodListName ? name.year : null),
      customName: Value(name is CustomListName ? name.value : null),
      shopId: Value(list.shopId?.value),
    );
  }

  ShoppingList _toList(ShoppingListRow row, List<ShoppingItem> items) =>
      ShoppingList.restored(
        id: Id<ShoppingList>(row.id),
        name: _toName(row),
        // A state written by a newer app is read as finished: the list
        // stays in the history, out of the way of the one being shopped.
        status: ListStatus.values.asNameMap()[row.status] ?? ListStatus.closed,
        items: items,
        shopId: switch (row.shopId) {
          final String shop => Id<StoreLayout>(shop),
          null => null,
        },
      );

  /// A row carries either a custom name or a month and year; save() never
  /// writes one without the other.
  ListName _toName(ShoppingListRow row) => switch (row.customName) {
    final String custom => CustomListName(custom),
    null => PeriodListName(month: row.periodMonth!, year: row.periodYear!),
  };
}
