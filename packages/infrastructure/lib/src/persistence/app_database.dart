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

/// The local SQLite store.
@DriftDatabase(tables: <Type>[ShoppingLists])
final class AppDatabase extends _$AppDatabase {
  /// Opens the store over the query executor `e`.
  new(super.e);

  @override
  int get schemaVersion => 1;
}
