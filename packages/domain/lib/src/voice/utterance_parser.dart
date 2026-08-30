import 'package:meta/meta.dart';

import '../shopping/item_label.dart';
import '../shopping/quantity.dart';
import 'lexicon.dart';
import 'parsed_item.dart';
import 'utterance.dart';

/// Turns what was said into things to buy.
@immutable
class UtteranceParser {
  /// Creates a parser.
  const UtteranceParser();

  /// Returns the items understood from [utterance].
  List<ParsedItem> parse(Utterance utterance) {
    final Lexicon lexicon = Lexicon.of(utterance.language);

    return <ParsedItem>[
      for (final String fragment in _fragments(utterance.text, lexicon))
        if (_item(fragment) case final ParsedItem item) item,
    ];
  }

  /// Splits on commas and on the language's conjunction, which is how people
  /// dictate more than one thing in a breath.
  Iterable<String> _fragments(String text, Lexicon lexicon) sync* {
    for (final String piece in text.split(RegExp(r'[,;]'))) {
      yield* piece.split(lexicon.conjunctionPattern);
    }
  }

  ParsedItem? _item(String fragment) {
    final String trimmed = fragment.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return ParsedItem(label: ItemLabel(trimmed), quantity: Quantity.single);
  }
}
