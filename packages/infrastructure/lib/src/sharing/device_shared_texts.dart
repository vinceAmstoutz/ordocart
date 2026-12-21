import 'dart:async';

import 'package:application/application.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Text shared to the app from another app's share sheet, through the
/// receive_sharing_intent plugin.
class DeviceSharedTexts implements SharedTexts {
  /// Who is handed what is shared, as last asked.
  void Function(String text)? _onShared;

  /// Whether shares are listened to: once, for as long as the app runs,
  /// however often [listen] is called again, such as when the language
  /// changes.
  var _listening = false;

  @override
  void listen(void Function(String text) onShared) {
    _onShared = onShared;
    if (_listening) return;
    _listening = true;
    final sharing = ReceiveSharingIntent.instance;
    // A share the plugin cannot read, such as styled text, is left out
    // rather than left to crash the app.
    sharing.getMediaStream().listen(_hand, onError: _leaveOut);
    // What was shared to open the app, handed over once only.
    unawaited(
      sharing
          .getInitialMedia()
          .then(_hand, onError: _leaveOut)
          .whenComplete(sharing.reset),
    );
  }

  /// Hands over the text in [shared]; images and files are not lists.
  void _hand(List<SharedMediaFile> shared) {
    for (final file in shared) {
      if (file.type == SharedMediaType.text) _onShared!(file.path);
    }
  }

  /// Leaves out a share that could not be read: nothing goes on the list.
  void _leaveOut(Object _) {}
}
