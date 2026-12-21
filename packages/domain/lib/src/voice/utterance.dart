import 'package:domain/src/voice/spoken_language.dart';
import 'package:meta/meta.dart';

/// What the shopper said, as recognised.
@immutable
class Utterance {
  /// Creates an utterance of [text] spoken in [language], or [typed] in it.
  const new({required this.text, required this.language, this.typed = false});

  /// The recognised words.
  final String text;

  /// The language they were spoken in.
  final SpokenLanguage language;

  /// Whether the shopper typed the words rather than said them: typed, they
  /// separate what they list themselves, "rice cakes, tuna salad".
  final bool typed;
}
