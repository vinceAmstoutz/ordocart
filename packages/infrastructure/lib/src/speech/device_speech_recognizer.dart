import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The device's own speech recognition, through the platform plugin.
final class DeviceSpeechRecognizer implements SpeechRecognizer {
  /// Creates the recognizer over [speech], the device plugin by default.
  new([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  static const Map<SpokenLanguage, String> _locales = <SpokenLanguage, String>{
    SpokenLanguage.english: 'en_US',
    SpokenLanguage.french: 'fr_FR',
    SpokenLanguage.spanish: 'es_ES',
    SpokenLanguage.german: 'de_DE',
  };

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
      listenOptions: SpeechListenOptions(
        localeId: _locales[language],
        partialResults: false,
        listenMode: ListenMode.dictation,
      ),
    );
    return await heard.future;
  }

  @override
  Future<void> stop() => _speech.stop();
}
