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
        if (_item(fragment, lexicon) case final ParsedItem item) item,
    ];
  }

  /// Splits on commas and on the language's conjunction, which is how people
  /// dictate more than one thing in a breath.
  Iterable<String> _fragments(String text, Lexicon lexicon) sync* {
    for (final String piece in text.split(RegExp(r'[,;]'))) {
      yield* piece.split(lexicon.conjunctionPattern);
    }
  }

  ParsedItem? _item(String fragment, Lexicon lexicon) {
    final List<String> tokens = _tokens(fragment);
    if (tokens.isEmpty) {
      return null;
    }

    var index = 0;
    final double? amount = _amount(tokens.first, lexicon);
    if (amount != null) {
      index += 1;
    }

    // A unit is only read directly after an amount. "two litres milk" has one;
    // "two apples" does not, and treating the thing itself as a unit would
    // leave the line with nothing to buy.
    MeasurementUnit? unit;
    if (amount != null && index < tokens.length) {
      unit = lexicon.units[tokens[index].toLowerCase()];
      if (unit != null) {
        index += 1;
      }
    }

    final List<String> words = tokens
        .sublist(index)
        .where(
          (String token) => !lexicon.fillers.contains(token.toLowerCase()),
        )
        .toList(growable: false);
    if (words.isEmpty) {
      return null;
    }

    return ParsedItem(
      label: ItemLabel(words.join(' ')),
      quantity: amount == null
          ? Quantity.single
          : Quantity(amount, unit ?? MeasurementUnit.piece),
    );
  }

  double? _amount(String token, Lexicon lexicon) =>
      double.tryParse(token.replaceAll(',', '.')) ??
      lexicon.numbers[token.toLowerCase()];

  List<String> _tokens(String fragment) => fragment
      .split(RegExp(r'\s+'))
      .map((String token) => token.replaceAll(RegExp(r'[.!?]+$'), ''))
      .where((String token) => token.isNotEmpty)
      .toList(growable: false);
}
