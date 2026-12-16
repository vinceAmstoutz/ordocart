import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The device's own speech recognition, through the platform plugin.
final class DeviceSpeechRecognizer implements SpeechRecognizer {
  /// Creates the recognizer over [speech], the device plugin by default.
  new([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  Completer<String?>? _heard;

  @override
  Future<String?> listen(SpokenLocale locale) async {
    // The plugin only takes its listeners on the first initialisation, so
    // they report to whichever listen is in progress. A failure (nothing
    // understood, no network for the recogniser) ends that listen: waiting
    // for a result that will never come froze the microphone button.
    if (!await _speech.initialize(
      onStatus: _onStatus,
      onError: (_) => _finish(null),
    )) {
      return null;
    }
    final heard = _heard = Completer<String?>();
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          _finish(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: locale.tag,
        partialResults: false,
        listenMode: ListenMode.dictation,
      ),
    );
    return await heard.future;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus) {
      _finish(null);
    }
  }

  void _finish(String? words) {
    final heard = _heard;
    if (heard != null && !heard.isCompleted) {
      heard.complete(words);
    }
  }

  @override
  Future<void> stop() => _speech.stop();
}
