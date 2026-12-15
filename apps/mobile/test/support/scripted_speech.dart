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

  @override
  Future<String?> listen(SpokenLocale locale) {
    listenedIn = locale;
    return pending?.future ?? Future.syncValue(heard);
  }

  @override
  Future<void> stop() async {}
}
