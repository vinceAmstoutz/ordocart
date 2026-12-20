import 'package:application/application.dart';

/// Text shared to the app from other apps, handed over when the test says.
class OfferedShares implements SharedTexts {
  void Function(String text)? _onShared;

  @override
  void listen(void Function(String text) onShared) => _onShared = onShared;

  /// Shares [text] to the app, as another app's share sheet would.
  void share(String text) => _onShared!(text);
}
