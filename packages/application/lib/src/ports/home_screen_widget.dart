import 'package:application/src/ports/launcher_shortcuts.dart';

/// A widget on the device's home screen showing what is left to find, with a
/// microphone that starts dictating as the launcher shortcut does.
abstract interface class HomeScreenWidget implements LauncherShortcuts {
  /// Shows [title] above [lines], one thing left to find per line.
  Future<void> show(String title, List<String> lines);
}
