import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// The local SQLite store. The schema lives in `tables.drift`.
@DriftDatabase(include: <String>{'tables.drift'})
final class AppDatabase extends _$AppDatabase {
  /// Opens the store over the query executor `e`.
  new(super.e);

  /// Opens the store kept on the device, creating it on first launch.
  new onDevice() : this(driftDatabase(name: 'ordocart'));

  /// Opens a throwaway store held in memory.
  new inMemory() : this(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      for (var version = from + 1; version <= to; version++) {
        // Each step is written with the version it reaches, or not at all:
        // an upgrade cut short goes on from there on the next launch.
        await transaction(() async {
          await _upgradeTo(version, migrator);
          await customStatement('PRAGMA user_version = $version');
        });
      }
    },
    // SQLite checks the links between tables only when asked, on each
    // connection.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _upgradeTo(int version, Migrator migrator) async {
    switch (version) {
      case 2:
        await _addMissing(migrator, shoppingLists, shoppingLists.shopId);
        // The list being shopped before lists had a shop stays in view:
        // it now belongs to the shop being walked.
        await customStatement(
          'UPDATE shopping_lists SET shop_id = '
          '(SELECT id FROM store_layouts WHERE is_active) '
          "WHERE status = 'open'",
        );
      case 3:
        await _addMissing(migrator, shoppingItems, shoppingItems.note);
      case 4:
        await migrator.createIndex(shoppingItemsByList);
        // Removing a shop left behind where it kept things.
        await customStatement(
          'DELETE FROM section_memories '
          'WHERE layout_id NOT IN (SELECT id FROM store_layouts)',
        );
    }
  }

  /// Adds [column] to [table], unless an earlier release added it in an
  /// upgrade cut short before it wrote the version it reached.
  Future<void> _addMissing(
    Migrator migrator,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    final present = await customSelect(
      'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
      variables: <Variable<Object>>[
        Variable<String>(table.actualTableName),
        Variable<String>(column.name),
      ],
    ).get();
    if (present.isEmpty) await migrator.addColumn(table, column);
  }
}
