import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The device's own speech recognition, through the platform plugin.
final class DeviceSpeechRecognizer implements SpeechRecognizer {
  /// Creates the recognizer over [speech], the device plugin by default.
  new([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  @override
  Future<String?> listen(SpokenLanguage language) async {
    if (!await _speech.initialize()) {
      return null;
    }
    final heard = Completer<String?>();
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          heard.complete(result.recognizedWords);
        }
      },
    );
    return await heard.future;
  }

  @override
  Future<void> stop() => _speech.stop();
}
