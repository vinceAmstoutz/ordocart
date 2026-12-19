/// Shortcuts the device's launcher offers outside the app, on a long press
/// of its icon or dragged onto the home screen.
abstract interface class LauncherShortcuts {
  /// Offers a shortcut titled [title] that starts dictating, and calls
  /// [onDictate] whenever the shopper uses it.
  Future<void> offerDictation(String title, void Function() onDictate);
}
