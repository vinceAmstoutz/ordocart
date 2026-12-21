import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';

/// A microphone that hears whatever the test says it heard.
class ScriptedSpeech implements SpeechRecognizer {
  /// What the next [listen] hears.
  String? heard;

  /// When set, [listen] keeps listening until this completes.
  Completer<String?>? pending;

  /// The locale of the last [listen].
  SpokenLocale? listenedIn;

  /// When set, [listen] fails for this reason.
  MicrophoneTrouble? trouble;

  @override
  Future<String?> listen(SpokenLocale locale) {
    listenedIn = locale;
    if (trouble case final MicrophoneTrouble trouble) {
      return Future.error(MicrophoneUnavailable(trouble));
    }
    return pending?.future ?? Future.syncValue(heard);
  }

  /// Stops a [pending] listen the way the device does: with what was heard.
  @override
  Future<void> stop() async {
    final listening = pending;
    if (listening != null && !listening.isCompleted) listening.complete(heard);
  }
}
