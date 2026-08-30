import 'package:meta/meta.dart';

import 'spoken_language.dart';

/// What the shopper said, as recognised.
@immutable
class Utterance {
  /// Creates an utterance of [text] spoken in [language].
  const Utterance({required this.text, required this.language});

  /// The recognised words.
  final String text;

  /// The language they were spoken in.
  final SpokenLanguage language;
}
