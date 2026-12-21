import 'package:application/application.dart';

/// Text shared to the app from other apps, handed over when the test says.
class OfferedShares implements SharedTexts {
  /// Shares that may hold [opened], the text shared to open the app: it is
  /// handed over as soon as shares are first listened to, as the device does.
  new({this.opened});

  /// The text shared to open the app, until it is handed over.
  String? opened;

  void Function(String text)? _onShared;

  @override
  void listen(void Function(String text) onShared) {
    _onShared = onShared;
    final shared = opened;
    opened = null;
    if (shared != null) onShared(shared);
  }

  /// Shares [text] to the app, as another app's share sheet would.
  void share(String text) => _onShared!(text);
}
