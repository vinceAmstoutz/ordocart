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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // An upgrade cut short leaves the store as it was, to be upgraded again
    // on the next launch.
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 2) {
        await migrator.addColumn(shoppingLists, shoppingLists.shopId);
        // The list being shopped before lists had a shop stays in view:
        // it now belongs to the shop being walked.
        await customStatement(
          'UPDATE shopping_lists SET shop_id = '
          '(SELECT id FROM store_layouts WHERE is_active) '
          "WHERE status = 'open'",
        );
      }
      if (from < 3) {
        await migrator.addColumn(shoppingItems, shoppingItems.note);
      }
    }),
  );
}
