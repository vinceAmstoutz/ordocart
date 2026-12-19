import 'package:application/application.dart';

/// A launcher that keeps the shortcut it was offered, for the test to use.
class RecordedShortcuts implements LauncherShortcuts {
  /// The title of the dictation shortcut, once offered.
  String? title;

  void Function()? _onDictate;

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    this.title = title;
    _onDictate = onDictate;
  }

  /// Uses the dictation shortcut, as a long press on the app icon would.
  void dictate() => _onDictate!();
}
