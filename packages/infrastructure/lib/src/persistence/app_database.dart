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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(shoppingLists, shoppingLists.shopId);
      }
    },
  );
}
