/// Text other apps share to this one, through the device's share sheet.
abstract interface class SharedTexts {
  /// Hands each text shared from now on, and one shared to open the app, to
  /// [onShared]; a later call replaces it.
  void listen(void Function(String text) onShared);
}
