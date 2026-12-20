/// The device's screen, kept on while the shopper needs it.
abstract interface class ScreenWake {
  /// Keeps the screen on while [awake]; otherwise it sleeps as usual.
  Future<void> keepAwake({required bool awake});
}
