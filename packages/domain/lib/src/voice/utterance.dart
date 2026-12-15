import 'package:domain/src/voice/spoken_language.dart';
import 'package:meta/meta.dart';

/// What the shopper said, as recognised.
@immutable
class Utterance {
  /// Creates an utterance of [text] spoken in [language].
  const new({required this.text, required this.language});

  /// The recognised words.
  final String text;

  /// The language they were spoken in.
  final SpokenLanguage language;
}
