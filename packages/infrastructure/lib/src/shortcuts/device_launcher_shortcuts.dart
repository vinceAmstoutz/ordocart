import 'package:application/application.dart';
import 'package:quick_actions/quick_actions.dart';

/// The launcher's shortcuts, through the quick_actions plugin.
class DeviceLauncherShortcuts implements LauncherShortcuts {
  static const String _dictate = 'dictate';

  /// The app's drawable resource drawn beside the shortcut.
  static const String _microphone = 'shortcut_dictate';

  final QuickActions _launcher = const QuickActions();

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    await _launcher.initialize((type) {
      if (type == _dictate) onDictate();
    });
    await _launcher.setShortcutItems(<ShortcutItem>[
      ShortcutItem(type: _dictate, localizedTitle: title, icon: _microphone),
    ]);
  }
}
