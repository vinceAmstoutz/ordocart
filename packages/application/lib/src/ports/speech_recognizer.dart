import 'package:domain/domain.dart';

/// Turns the shopper's voice into text.
abstract interface class SpeechRecognizer {
  /// Listens until the shopper stops talking and returns what was said in
  /// [language], or null when nothing was heard or the microphone is
  /// unavailable.
  Future<String?> listen(SpokenLanguage language);

  /// Stops listening early; whatever was heard so far is returned by [listen].
  Future<void> stop();
}
