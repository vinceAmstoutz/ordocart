import 'package:application/application.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// How the shopper swipes items away, kept in the local SQLite store.
final class DriftGestureSettings implements GestureSettings {
  /// Creates the settings over [_database].
  const new(this._database);

  static const String _deleteSide = 'deleteSide';

  final AppDatabase _database;

  @override
  Future<SwipeSide> deleteSide() async {
    final query = _database.select(_database.preferences)
      ..where((preference) => preference.key.equals(_deleteSide));
    final row = await query.getSingleOrNull();
    return row == null ? SwipeSide.left : SwipeSide.values.byName(row.value);
  }

  @override
  Future<void> deleteOn(SwipeSide side) => _database
      .into(_database.preferences)
      .insertOnConflictUpdate(
        PreferencesCompanion.insert(key: _deleteSide, value: side.name),
      );
}
