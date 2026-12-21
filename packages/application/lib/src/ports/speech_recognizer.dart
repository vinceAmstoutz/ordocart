import 'package:domain/domain.dart';

/// Turns the shopper's voice into text.
abstract interface class SpeechRecognizer {
  /// Listens until the shopper stops talking and returns what was said in
  /// [locale], or null when nothing was heard.
  ///
  /// Throws [MicrophoneUnavailable] when the microphone could not listen.
  Future<String?> listen(SpokenLocale locale);

  /// Stops listening early; whatever was heard so far is returned by [listen].
  Future<void> stop();
}

/// Why the microphone could not listen.
enum MicrophoneTrouble {
  /// The shopper has not let the app use the microphone.
  denied,

  /// The phone cannot recognise speech on the phone itself, or not in the
  /// language asked for.
  unavailable,

  /// Anything else went wrong: trying again may work.
  failed,
}

/// The microphone could not listen, for the [trouble] given.
final class MicrophoneUnavailable implements Exception {
  /// Says the microphone could not listen because of [trouble].
  const new(this.trouble);

  /// Why it could not listen.
  final MicrophoneTrouble trouble;
}
