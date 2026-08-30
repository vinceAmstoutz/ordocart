import 'package:meta/meta.dart';

import '../shopping/item_label.dart';
import '../shopping/quantity.dart';
import 'parsed_item.dart';
import 'utterance.dart';

/// Turns what was said into things to buy.
@immutable
class UtteranceParser {
  /// Creates a parser.
  const UtteranceParser();

  /// Returns the items understood from [utterance].
  List<ParsedItem> parse(Utterance utterance) {
    final String? label = _cleaned(utterance.text);
    if (label == null) {
      return const <ParsedItem>[];
    }

    return <ParsedItem>[
      ParsedItem(label: ItemLabel(label), quantity: Quantity.single),
    ];
  }

  String? _cleaned(String raw) {
    final String trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
