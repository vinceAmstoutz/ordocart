import 'package:application/application.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// How the shopper swipes items away, kept in the local SQLite store.
final class DriftGestureSettings implements GestureSettings {
  /// Creates the settings over [_database].
  const new(this._database);

  static const String _deleteSide = 'deleteSide';
  static const String _swipeTour = 'swipeTourSeen';

  final AppDatabase _database;

  @override
  Future<SwipeSide> deleteSide() async =>
      // Unset, or a side written by a newer app: the left.
      SwipeSide.values.asNameMap()[await _read(_deleteSide)] ?? SwipeSide.left;

  @override
  Future<void> deleteOn(SwipeSide side) => _write(_deleteSide, side.name);

  @override
  Future<bool> hasSeenSwipeTour() async => await _read(_swipeTour) != null;

  @override
  Future<void> sawSwipeTour() => _write(_swipeTour, 'yes');

  Future<String?> _read(String key) async {
    final query = _database.select(_database.preferences)
      ..where((preference) => preference.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<void> _write(String key, String value) => _database
      .into(_database.preferences)
      .insertOnConflictUpdate(
        PreferencesCompanion.insert(key: key, value: value),
      );
}
