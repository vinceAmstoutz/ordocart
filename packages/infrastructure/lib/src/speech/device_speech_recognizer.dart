import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The device's own speech recognition, through the platform plugin.
final class DeviceSpeechRecognizer implements SpeechRecognizer {
  /// Creates the recognizer over [speech], the device plugin by default.
  ///
  /// A device that has not said it is listening within `startGrace` never
  /// will: still busy with the listen before, it refuses without a word.
  new({SpeechToText? speech, this._startGrace = const Duration(seconds: 4)})
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  final Duration _startGrace;

  Completer<String?>? _heard;
  bool _started = false;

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
    _started = false;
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
    unawaited(
      Future<void>.delayed(_startGrace, () {
        if (!_started) _finish(null);
      }),
    );
    return await heard.future;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      _started = true;
    } else if (status == SpeechToText.doneStatus) {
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
