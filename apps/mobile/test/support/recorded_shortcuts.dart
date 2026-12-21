import 'package:application/application.dart';

/// A launcher that keeps the shortcut it was offered, for the test to use.
class RecordedShortcuts implements LauncherShortcuts {
  /// A launcher whose shortcut [opened] the app: it is used as soon as it is
  /// offered, as the launcher hands over the shortcut that started the app.
  RecordedShortcuts({this.opened = false});

  /// Whether the shortcut started the app.
  final bool opened;

  /// The title of the dictation shortcut, once offered.
  String? title;

  void Function()? _onDictate;

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    this.title = title;
    _onDictate = onDictate;
    if (opened) onDictate();
  }

  /// Uses the dictation shortcut, as a long press on the app icon would.
  void dictate() => _onDictate!();
}
