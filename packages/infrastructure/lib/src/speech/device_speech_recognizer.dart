import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The device's own speech recognition, through the platform plugin.
final class DeviceSpeechRecognizer implements SpeechRecognizer {
  /// Creates the recognizer over [speech], the device plugin by default.
  ///
  /// A device that has not said it is listening within `startGrace` never
  /// will: still busy with the listen before, it refuses without a word.
  ///
  /// Stopped, or done on its own, it waits `stopGrace` for what was said,
  /// then for nothing.
  new({
    SpeechToText? speech,
    this._startGrace = const Duration(seconds: 4),
    this._stopGrace = const Duration(seconds: 2),
  }) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  final Duration _startGrace;
  final Duration _stopGrace;

  Completer<String?>? _heard;
  bool _started = false;

  @override
  Future<String?> listen(SpokenLocale locale) async {
    // The plugin only takes its listeners on the first initialisation, so
    // they report to whichever listen is in progress. A failure (nothing
    // understood, no network for the recogniser) ends that listen: waiting
    // for a result that will never come froze the microphone button.
    if (!await _speech.initialize(onStatus: _onStatus, onError: _onError)) {
      // Not allowed, the microphone can only be allowed again in the phone's
      // settings; allowed, the phone has no speech recognition to use.
      throw MicrophoneUnavailable(
        await _speech.hasPermission
            ? MicrophoneTrouble.unavailable
            : MicrophoneTrouble.denied,
      );
    }
    // A listen still waiting would never be answered: the device reports to
    // this one now.
    _finish(null);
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
        // Kept on the phone where it can recognise speech itself; elsewhere
        // the recogniser is asked to prefer working offline.
        onDevice: true,
      ),
    );
    unawaited(
      Future<void>.delayed(_startGrace, () {
        // Only this listen: a later one has its own time to start.
        if (!_started && identical(_heard, heard)) _finish(null);
      }),
    );
    return await heard.future;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      _started = true;
      return;
    }
    // Android says it has stopped, and is done, before it sends what it
    // heard: the words come a moment later, so the listen ends with nothing
    // only once they have had their time.
    _finishUnheardAfter(_stopGrace);
  }

  /// Ends the listen in progress now with nothing heard, unless what was
  /// said comes within [grace] or another listen has started since.
  void _finishUnheardAfter(Duration grace) {
    final waiting = _heard;
    unawaited(
      Future<void>.delayed(grace, () {
        if (identical(_heard, waiting)) _finish(null);
      }),
    );
  }

  /// What the recogniser's errors mean, besides nothing heard.
  static const Map<String, MicrophoneTrouble> _troubles = {
    'error_permission': MicrophoneTrouble.denied,
    'error_language_unavailable': MicrophoneTrouble.unavailable,
    'error_language_not_supported': MicrophoneTrouble.unavailable,
  };

  /// The recogniser's errors that only mean nothing was heard.
  static const Set<String> _unheard = {
    'error_no_match',
    'error_speech_timeout',
    'error_client',
  };

  /// Ends the listen in progress on [error]: with nothing heard, or saying
  /// why the microphone could not listen.
  void _onError(SpeechRecognitionError error) {
    final message = error.errorMsg;
    if (_unheard.contains(message)) return _finish(null);
    final heard = _heard;
    if (heard != null && !heard.isCompleted) {
      heard.completeError(
        MicrophoneUnavailable(_troubles[message] ?? MicrophoneTrouble.failed),
      );
    }
  }

  void _finish(String? words) {
    final heard = _heard;
    if (heard != null && !heard.isCompleted) {
      heard.complete(words);
    }
  }

  @override
  Future<void> stop() async {
    final stopped = _heard;
    await _speech.stop();
    // The device normally answers a stop with what it heard and "done"; a
    // device that stopped listening on its own says nothing more.
    // Only the listen stopped: one started since has its own time.
    if (identical(_heard, stopped)) _finishUnheardAfter(_stopGrace);
  }
}
