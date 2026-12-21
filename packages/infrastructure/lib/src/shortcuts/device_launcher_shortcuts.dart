import 'dart:convert';
import 'dart:math';

import 'package:application/application.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/persistence/app_database.dart';
import 'package:quick_actions/quick_actions.dart';

/// The launcher's shortcuts, through the quick_actions plugin.
///
/// The plugin hands the shortcut's type to the app's exported launcher
/// activity, where any other app could send it too. The type is therefore a
/// secret of 128 random bits rather than a name: only the launcher, which
/// alone can read the shortcut, knows it, and a launch under any other type
/// is ignored.
class DeviceLauncherShortcuts implements LauncherShortcuts {
  /// Offers shortcuts whose type is kept in [_database].
  new(this._database);

  final AppDatabase _database;

  /// Where the type is kept, so that a shortcut published by an earlier run
  /// still dictates.
  static const String _key = 'dictationShortcut';

  /// The app's drawable resource drawn beside the shortcut.
  static const String _microphone = 'shortcut_dictate';

  final QuickActions _launcher = const QuickActions();

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    final dictate = await _secretType();
    await _launcher.initialize((type) {
      if (type == dictate) onDictate();
    });
    await _launcher.setShortcutItems(<ShortcutItem>[
      ShortcutItem(type: dictate, localizedTitle: title, icon: _microphone),
    ]);
  }

  /// The type kept from an earlier run, or one drawn and kept on the first.
  Future<String> _secretType() async {
    final random = Random.secure();
    final bits = List<int>.generate(16, (_) => random.nextInt(256));
    final drawn = 'dictate.${base64Url.encode(bits).replaceAll('=', '')}';
    // Kept only if none is yet, so that offers racing on the first run all
    // read back the one that was kept first.
    await _database
        .into(_database.preferences)
        .insert(
          PreferencesCompanion.insert(key: _key, value: drawn),
          mode: InsertMode.insertOrIgnore,
        );
    final query = _database.select(_database.preferences)
      ..where((preference) => preference.key.equals(_key));
    return (await query.getSingle()).value;
  }
}
