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

/// The shops the shopper walks, one row per shop.
@DataClassName('StoreLayoutRow')
class StoreLayouts extends Table {
  /// Identity.
  TextColumn get id => text()();

  /// What the shop is called.
  TextColumn get name => text()();

  /// Whether this is the shop currently being walked.
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// The aisles of each shop, one row per aisle.
@DataClassName('StoreSectionRow')
class StoreSections extends Table {
  /// Identity.
  TextColumn get id => text()();

  /// The shop the aisle belongs to.
  TextColumn get layoutId => text().references(StoreLayouts, #id)();

  /// Where the aisle falls in the walk, from zero.
  IntColumn get position => integer()();

  /// What the aisle is called.
  TextColumn get name => text()();

  /// The seed it came from, as `SeededSection.name`, or null.
  TextColumn get seededFrom => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Which aisle each thing was last found in, per shop.
@DataClassName('SectionMemoryRow')
class SectionMemories extends Table {
  /// The normalised label of the thing.
  TextColumn get label => text()();

  /// The shop it was found in.
  TextColumn get layoutId => text()();

  /// The aisle it was found in.
  TextColumn get sectionId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{label, layoutId};
}

/// The shopper's settings, one row per setting.
@DataClassName('PreferenceRow')
class Preferences extends Table {
  /// What the setting is.
  TextColumn get key => text()();

  /// Its value.
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

/// The local SQLite store.
@DriftDatabase(
  tables: <Type>[
    ShoppingLists,
    ShoppingItems,
    StoreLayouts,
    StoreSections,
    SectionMemories,
    Preferences,
  ],
)
final class AppDatabase extends _$AppDatabase {
  /// Opens the store over the query executor `e`.
  new(super.e);

  @override
  int get schemaVersion => 1;
}
