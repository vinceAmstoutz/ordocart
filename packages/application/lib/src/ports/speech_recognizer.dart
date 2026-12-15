import 'package:domain/domain.dart';

/// Turns the shopper's voice into text.
abstract interface class SpeechRecognizer {
  /// Listens until the shopper stops talking and returns what was said in
  /// [locale], or null when nothing was heard or the microphone is
  /// unavailable.
  Future<String?> listen(SpokenLocale locale);

  /// Stops listening early; whatever was heard so far is returned by [listen].
  Future<void> stop();
}
