import 'dart:convert';
import 'dart:math';

import 'package:application/application.dart';
import 'package:quick_actions/quick_actions.dart';

/// The launcher's shortcuts, through the quick_actions plugin.
///
/// The plugin hands the shortcut's type to the app's exported launcher
/// activity, where any other app could send it too. The type is therefore a
/// secret of 128 random bits rather than a name: only the launcher, which
/// alone can read the shortcut, knows it, and a launch under any other type
/// is ignored.
class DeviceLauncherShortcuts implements LauncherShortcuts {
  /// The app's drawable resource drawn beside the shortcut.
  static const String _microphone = 'shortcut_dictate';

  final QuickActions _launcher = const QuickActions();

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    final dictate = _secretType();
    await _launcher.initialize((type) {
      if (type == dictate) onDictate();
    });
    await _launcher.setShortcutItems(<ShortcutItem>[
      ShortcutItem(type: dictate, localizedTitle: title, icon: _microphone),
    ]);
  }

  static String _secretType() {
    final random = Random.secure();
    final bits = List<int>.generate(16, (_) => random.nextInt(256));
    return 'dictate.${base64Url.encode(bits).replaceAll('=', '')}';
  }
}
