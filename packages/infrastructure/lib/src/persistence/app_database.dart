import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Shopping lists, one row per list.
@DataClassName('ShoppingListRow')
class ShoppingLists extends Table {
  /// Identity.
  TextColumn get id => text()();

  /// `open` or `closed`, as `ListStatus.name`.
  TextColumn get status => text()();

  /// The month of a list named after its period, null for a custom name.
  IntColumn get periodMonth => integer().nullable()();

  /// The year of a list named after its period, null for a custom name.
  IntColumn get periodYear => integer().nullable()();

  /// The name the shopper typed, null for a list named after its period.
  TextColumn get customName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// The items on the shopping lists, one row per line.
@DataClassName('ShoppingItemRow')
class ShoppingItems extends Table {
  /// Identity.
  TextColumn get id => text()();

  /// The list the item is on.
  TextColumn get listId => text().references(ShoppingLists, #id)();

  /// Where the item sits on its list, from zero.
  IntColumn get position => integer()();

  /// What to buy.
  TextColumn get label => text()();

  /// How much of it.
  RealColumn get amount => real()();

  /// What the amount is counted in, as `MeasurementUnit.name`.
  TextColumn get unit => text()();

  /// Where it has got to, as `ItemStatus.name`.
  TextColumn get status => text()();

  /// The section it is found in, once known.
  TextColumn get sectionId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// The local SQLite store.
@DriftDatabase(tables: <Type>[ShoppingLists, ShoppingItems])
final class AppDatabase extends _$AppDatabase {
  /// Opens the store over the query executor `e`.
  new(super.e);

  @override
  int get schemaVersion => 1;
}
