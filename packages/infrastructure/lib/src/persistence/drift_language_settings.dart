import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// The chosen app language, kept in the local SQLite store.
final class DriftLanguageSettings implements LanguageSettings {
  /// Creates the settings over [_database].
  const new(this._database);

  static const String _key = 'language';

  final AppDatabase _database;

  @override
  Future<SpokenLocale?> chosen() async {
    final query = _database.select(_database.preferences)
      ..where((preference) => preference.key.equals(_key));
    final row = await query.getSingleOrNull();
    // Unset, or a language written by a newer app: the device's.
    return SpokenLocale.values.asNameMap()[row?.value];
  }

  @override
  Future<void> choose(SpokenLocale locale) => _database
      .into(_database.preferences)
      .insertOnConflictUpdate(
        PreferencesCompanion.insert(key: _key, value: locale.name),
      );

  @override
  Future<void> forgetChoice() => (_database.delete(
    _database.preferences,
  )..where((preference) => preference.key.equals(_key))).go();
}
