import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// The local SQLite store. The schema lives in `tables.drift`.
@DriftDatabase(include: <String>{'tables.drift'})
final class AppDatabase extends _$AppDatabase {
  /// Opens the store over the query executor `e`.
  new(super.e);

  @override
  int get schemaVersion => 1;
}
