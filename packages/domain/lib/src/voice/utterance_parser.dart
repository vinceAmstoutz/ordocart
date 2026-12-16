import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/shopping/quantity.dart';
import 'package:domain/src/voice/lexicon.dart';
import 'package:domain/src/voice/parsed_item.dart';
import 'package:domain/src/voice/utterance.dart';
import 'package:meta/meta.dart';

/// Turns what was said into things to buy.
@immutable
class UtteranceParser {
  /// Creates a parser.
  const new();

  /// Returns the items understood from [utterance].
  List<ParsedItem> parse(Utterance utterance) {
    final lexicon = Lexicon.of(utterance.language);

    return <ParsedItem>[
      for (final String fragment in _fragments(utterance.text, lexicon))
        if (_item(fragment, lexicon) case final ParsedItem item) item,
    ];
  }

  /// Splits on commas and on the language's conjunction, which is how people
  /// dictate more than one thing in a breath.
  Iterable<String> _fragments(String text, Lexicon lexicon) sync* {
    // Phones often write the typographic apostrophe of "j’ai".
    final plain = text.replaceAll('\u2019', "'");
    for (final piece in plain.split(RegExp('[,;]'))) {
      yield* piece
          .replaceFirst(lexicon.requestPattern, '')
          .split(lexicon.conjunctionPattern);
    }
  }

  ParsedItem? _item(String fragment, Lexicon lexicon) {
    final tokens = _tokens(fragment)
        .map((token) => _withoutElidedFiller(token, lexicon))
        .where((token) => !lexicon.fillers.contains(token.toLowerCase()))
        .toList(growable: false);
    if (tokens.isEmpty) {
      return null;
    }

    final amount = _amount(tokens.first, lexicon);
    var index = amount == null ? 0 : 1;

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

    final words = tokens.sublist(index);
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

  /// "d'œufs" is "de" and "œufs" said as one word: keeps "œufs".
  String _withoutElidedFiller(String token, Lexicon lexicon) {
    final joined = token.indexOf("'") + 1;
    final elided = token.substring(0, joined).toLowerCase();
    return lexicon.fillers.contains(elided) ? token.substring(joined) : token;
  }

  double? _amount(String token, Lexicon lexicon) =>
      double.tryParse(token.replaceAll(',', '.')) ??
      lexicon.numbers[token.toLowerCase()];

  List<String> _tokens(String fragment) => fragment
      .split(RegExp(r'\s+'))
      .map((token) => token.replaceAll(RegExp(r'[.!?]+$'), ''))
      .where((token) => token.isNotEmpty)
      .toList(growable: false);
}
