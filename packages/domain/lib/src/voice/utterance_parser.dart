import 'package:domain/src/shopping/item_label.dart';
import 'package:domain/src/shopping/quantity.dart';
import 'package:domain/src/store/product_catalogue.dart';
import 'package:domain/src/store/store_section.dart';
import 'package:domain/src/voice/lexicon.dart';
import 'package:domain/src/voice/parsed_item.dart';
import 'package:domain/src/voice/spoken_language.dart';
import 'package:domain/src/voice/utterance.dart';
import 'package:meta/meta.dart';

/// Turns what was said into things to buy.
@immutable
class UtteranceParser {
  /// Creates a parser that tells products said in a row apart by the names
  /// [_catalogue] knows.
  const new({
    this._catalogue = const ProductCatalogue(
      <SpokenLanguage, Map<String, SeededSection>>{},
    ),
  });

  final ProductCatalogue _catalogue;

  /// What marks a figure as a count of the product: "lardons ×2".
  static const String _count = '×';

  /// Returns the items understood from [utterance]. What was said can run
  /// products together, "lait pain", so it is split where a product the
  /// catalogue knows starts; what was typed is split only where the shopper
  /// separated it, so a name such as "rice cakes" stays whole.
  List<ParsedItem> parse(Utterance utterance) {
    final lexicon = Lexicon.of(utterance.language);

    return <ParsedItem>[
      for (final said in _fragments(utterance, lexicon))
        for (final fragment
            in utterance.typed
                ? [said]
                : _byProduct(said, utterance.language, lexicon))
          if (_item(fragment, utterance.language, lexicon)
              case final ParsedItem item)
            item,
    ];
  }

  /// Splits what was said into one fragment per thing to buy: on commas, on
  /// the language's conjunction, and before each amount said after a product,
  /// which is how people dictate more than one thing in a breath:
  /// "pâte feuilletée 500 g gruyère 2 œufs".
  Iterable<List<String>> _fragments(
    Utterance utterance,
    Lexicon lexicon,
  ) sync* {
    // Phones often write the typographic apostrophe of "j’ai".
    final plain = Lexicon.withPlainApostrophes(utterance.text);
    // A comma between two figures is a decimal one: "1,5 kg".
    for (final piece in plain.split(RegExp(r';|(?<!\d),|,(?!\d)'))) {
      yield* _withQuantitiesAttached(
        _split(piece, utterance.language, lexicon),
        lexicon,
      );
    }
  }

  /// Splits [fragment] where a product the catalogue knows starts right
  /// after another, or after an article that follows another: "lait pain",
  /// "lait des œufs". A word it does not know never splits, so "café au
  /// lait" and names it lacks stay whole.
  Iterable<List<String>> _byProduct(
    List<String> fragment,
    SpokenLanguage language,
    Lexicon lexicon,
  ) sync* {
    var current = <String>[];
    var afterName = false;
    var nameEnd = 0;
    for (var index = 0; index < fragment.length; index++) {
      if (index >= nameEnd) {
        final length = _nameLengthAt(fragment, index, language, lexicon);
        final determiner = _determinerLength(fragment, index, lexicon);
        final opensAnother =
            afterName &&
            determiner > 0 &&
            _nameLengthAt(fragment, index + determiner, language, lexicon) > 0;
        final startsAnother =
            length > 0 &&
            afterName &&
            !_isBrandAt(fragment, index, length, language);
        if (startsAnother || opensAnother) {
          yield current;
          current = <String>[];
        }
        afterName = length > 0;
        nameEnd = index + length;
      }
      current.add(fragment[index]);
    }
    yield current;
  }

  /// Whether the [length] words of [fragment] from [index] name a brand,
  /// which belongs with the product said before it: "jambon herta".
  bool _isBrandAt(
    List<String> fragment,
    int index,
    int length,
    SpokenLanguage language,
  ) => _catalogue.isBrand(
    fragment.sublist(index, index + length).join(' ').toLowerCase(),
    language,
  );

  /// How many words of [fragment] from [index] name a product the catalogue
  /// knows, however the recogniser wrote the first one: "l'huile", "eux".
  int _nameLengthAt(
    List<String> fragment,
    int index,
    SpokenLanguage language,
    Lexicon lexicon,
  ) {
    final bare = [
      for (final (at, word) in fragment.indexed)
        if (at == index) _heard(word, lexicon) else word,
    ];
    return _catalogue.longestNameAt(bare, index, language);
  }

  /// [word] as the shopper meant it: "eux" is "œufs", and "l'huile" is
  /// "huile".
  String _heard(String word, Lexicon lexicon) =>
      lexicon.homophones[word.toLowerCase()] ??
      _elidedFiller(word, lexicon) ??
      word;

  /// How many words of [fragment] from [index] introduce a thing to buy:
  /// one for an article, "**des** œufs", two for a partitive, "**de la**
  /// farine", one for a partitive before an elided article, "**de** l'huile",
  /// and none otherwise.
  int _determinerLength(List<String> fragment, int index, Lexicon lexicon) {
    if (lexicon.articles.contains(fragment[index].toLowerCase())) return 1;
    final partitive = lexicon.partitives.contains(
      fragment[index].toLowerCase(),
    );
    final next = fragment.skip(index + 1).firstOrNull;
    if (!partitive || next == null) return 0;
    if (lexicon.articles.contains(next.toLowerCase())) return 2;
    return _elidedFiller(next, lexicon) == null ? 0 : 1;
  }

  List<List<String>> _split(
    String piece,
    SpokenLanguage language,
    Lexicon lexicon,
  ) {
    final fragments = <List<String>>[<String>[]];
    final spoken = _withoutDestination(_tokens(piece, lexicon), lexicon);
    final tokens = _withoutRequest(spoken, language, lexicon);
    for (final (index, token) in tokens.indexed) {
      // "un kilo et demi": the half belongs to the amount before it.
      final joins =
          lexicon.conjunctions.contains(token.toLowerCase()) &&
          !(_measures(fragments.last.lastOrNull, lexicon) &&
              _addsHalf(tokens, index, lexicon));
      final opensAnother =
          _amount(token, lexicon) != null &&
          fragments.last.isNotEmpty &&
          !_endsWithAmount(fragments.last, lexicon);
      if (joins || opensAnother) {
        fragments.add(<String>[]);
      }
      // "milk and also bread": asking that opens a thing is not part of it.
      final asks = fragments.last.isEmpty && _asksAt(tokens, index, lexicon);
      if (!joins && !asks) {
        fragments.last.add(token);
      }
    }
    return fragments;
  }

  /// Whether [fragment] ends with an amount, or with an amount and an
  /// article that the next word measures: "half a" before "dozen".
  bool _endsWithAmount(List<String> fragment, Lexicon lexicon) {
    final last = fragment.last;
    if (_saysAmount(last, lexicon)) return true;
    return fragment.length > 1 &&
        lexicon.singularArticles.contains(last.toLowerCase()) &&
        _saysAmount(fragment[fragment.length - 2], lexicon);
  }

  /// Whether [token] is an amount, or a half of what follows it.
  bool _saysAmount(String token, Lexicon lexicon) =>
      _amount(token, lexicon) != null ||
      lexicon.halves.contains(token.toLowerCase());

  /// An amount with nothing after it but its unit was said after its
  /// product, "lait 2 litres", or a count, "poulet x2": it is that product's
  /// quantity. A bare figure said after a product is part of its name:
  /// "bière 1664".
  List<List<String>> _withQuantitiesAttached(
    List<List<String>> fragments,
    Lexicon lexicon,
  ) {
    final attached = <List<String>>[];
    for (final fragment in fragments) {
      if (attached.isNotEmpty && _isQuantityOnly(fragment, lexicon)) {
        attached.last =
            fragment.length == 1 && !fragment.single.startsWith(_count)
            ? [...attached.last, ...fragment]
            : [...fragment, ...attached.last];
      } else {
        attached.add(fragment);
      }
    }
    return attached;
  }

  bool _isQuantityOnly(List<String> fragment, Lexicon lexicon) =>
      fragment.isNotEmpty &&
      _amount(fragment.first, lexicon) != null &&
      fragment
          .skip(1)
          .every((token) => lexicon.units.containsKey(token.toLowerCase()));

  /// Drops where the shopper said to put what they asked for: "add milk
  /// **to the list**".
  List<String> _withoutDestination(List<String> spoken, Lexicon lexicon) {
    if (!lexicon.lists.contains(spoken.lastOrNull?.toLowerCase())) {
      return spoken;
    }
    final destination = spoken.lastIndexWhere(
      (token) => lexicon.destinations.contains(token.toLowerCase()),
    );
    return destination < 0 ? spoken : spoken.sublist(0, destination);
  }

  /// Drops however the shopper asked. Requests are made of pronouns and
  /// verbs of asking, which product names lack: when an article or an amount
  /// follows such words, what to buy starts there ("est-ce que tu peux
  /// rajouter du lait"); otherwise the request words leading the sentence go
  /// ("il me faut œufs"), and so do they when a product the catalogue knows
  /// comes first. Only the first thing asked for is searched, so the
  /// products said before the next one stay: "I need butter and some ham".
  List<String> _withoutRequest(
    List<String> spoken,
    SpokenLanguage language,
    Lexicon lexicon,
  ) {
    final firstThing = spoken.takeWhile(
      (token) => !lexicon.conjunctions.contains(token.toLowerCase()),
    );
    final start = firstThing.toList().indexWhere(
      (token) => _opensProduct(token, lexicon),
    );
    if (start > 0 &&
        spoken.take(start).any((token) => lexicon.asks(token)) &&
        !_namesProductBefore(spoken, start, language, lexicon)) {
      return spoken.sublist(start);
    }
    final asking = Iterable<int>.generate(spoken.length)
        .takeWhile((index) => _asksAt(spoken, index, lexicon))
        .length;
    return spoken.sublist(asking);
  }

  /// Whether the word of [tokens] at [index] asks. A unit that asks, "can",
  /// asks only when more asking follows, "can you add milk"; otherwise it
  /// names the thing: "can opener".
  bool _asksAt(List<String> tokens, int index, Lexicon lexicon) {
    final token = tokens[index];
    if (!lexicon.asks(token)) return false;
    if (!lexicon.units.containsKey(token.toLowerCase())) return true;
    final next = tokens.elementAtOrNull(index + 1);
    return next != null && lexicon.asks(next);
  }

  /// Whether a product the catalogue knows is said before [end]: "il me faut
  /// tomate pour la sauce" asks for the tomato, not the sauce.
  bool _namesProductBefore(
    List<String> spoken,
    int end,
    SpokenLanguage language,
    Lexicon lexicon,
  ) =>
      Iterable<int>.generate(end)
          .any((index) => _nameLengthAt(spoken, index, language, lexicon) > 0);

  bool _opensProduct(String token, Lexicon lexicon) =>
      lexicon.articles.contains(token.toLowerCase()) ||
      _elidedFiller(token, lexicon) != null ||
      _amount(token, lexicon) != null;

  ParsedItem? _item(
    List<String> fragment,
    SpokenLanguage language,
    Lexicon lexicon,
  ) {
    final tokens = _withoutLeadingFillers(fragment, lexicon);
    if (tokens.isEmpty) {
      return null;
    }

    var amount =
        _amount(tokens.first, lexicon) ?? _measuredHalf(tokens, lexicon);
    var index = amount == null ? 0 : 1;
    // "ein halbes Kilo": a half said after the amount halves it.
    if (amount != null &&
        _measuredHalf(tokens.sublist(index), lexicon) != null) {
      amount *= .5;
      index += 1;
    }
    // "half a dozen", "half a kilo": the article goes with what the amount
    // is a part of.
    if (amount != null && _articleBeforeMeasure(tokens, index, lexicon)) {
      index += 1;
    }
    if (amount != null && index < tokens.length) {
      final multiplier = lexicon.multipliers[tokens[index].toLowerCase()];
      if (multiplier != null) {
        amount *= multiplier;
        index += 1;
      }
    }

    // "a bottle of wine" asks for one bottle; "a bottle" alone and "a bottle
    // opener" are the thing itself.
    if (amount == null &&
        tokens.length > 1 &&
        lexicon.singularArticles.contains(fragment.first.toLowerCase()) &&
        lexicon.units.containsKey(tokens.first.toLowerCase()) &&
        lexicon.fillers.contains(tokens[1].toLowerCase())) {
      amount = 1;
    }

    // A unit is only read directly after an amount. "two litres milk" has one;
    // "two apples" does not, and treating the thing itself as a unit would
    // leave the line with nothing to buy.
    MeasurementUnit? unit;
    String? unitWord;
    if (amount != null && index < tokens.length) {
      unit = lexicon.units[tokens[index].toLowerCase()];
      if (unit != null) {
        unitWord = tokens[index];
        index += 1;
      }
    }
    // "un kilo et demi" is one and a half kilos.
    if (amount != null && _addsHalf(tokens, index, lexicon)) {
      amount += .5;
      index += 2;
    }

    final named = _withoutLeadingFillers(tokens.sublist(index), lexicon);
    final words = [
      for (final word in _withoutTrailingFillers(named, lexicon))
        lexicon.homophones[word.toLowerCase()] ?? word,
    ];
    // "7 up": when only asking follows the figure, the figure is part of
    // the name.
    if (words.isEmpty && amount != null && named.isNotEmpty) {
      return ParsedItem(
        label: ItemLabel(tokens.join(' ')),
        quantity: Quantity.single,
      );
    }
    // "two bottles": a unit that nothing follows is the thing counted.
    if (words.isEmpty && unitWord != null) {
      return ParsedItem(
        label: ItemLabel(unitWord),
        quantity: Quantity(amount!, MeasurementUnit.piece),
      );
    }
    if (words.isEmpty) {
      return null;
    }

    final asksForOne =
        amount == null &&
        words.length == 1 &&
        lexicon.singularArticles.contains(fragment.first.toLowerCase());
    return ParsedItem(
      label: ItemLabel(
        asksForOne
            ? _catalogue.singularOf(words.single, language)
            : words.join(' '),
      ),
      quantity: amount == null
          ? Quantity.single
          : Quantity(amount, unit ?? MeasurementUnit.piece),
    );
  }

  /// Drops the courtesy said after a product, "pan por favor", and the end
  /// of a request said last, as German puts its verbs: "Milch hinzufügen".
  Iterable<String> _withoutTrailingFillers(
    List<String> tokens,
    Lexicon lexicon,
  ) => tokens.reversed
      .skipWhile(
        (token) =>
            lexicon.fillers.contains(token.toLowerCase()) ||
            lexicon.asks(token),
      )
      .toList()
      .reversed;

  /// Drops the small words said before a product or its amount, "du lait",
  /// "2 kilos de pommes", but none inside its name: "sauce à la tomate". A
  /// filler elided onto the first word is dropped too: "d'œufs" keeps "œufs".
  List<String> _withoutLeadingFillers(List<String> tokens, Lexicon lexicon) {
    final rest = tokens
        .skipWhile((token) => lexicon.fillers.contains(token.toLowerCase()))
        .toList();
    if (rest.isNotEmpty) {
      rest.first = _elidedFiller(rest.first, lexicon) ?? rest.first;
    }
    return rest;
  }

  /// What follows a filler elided onto [token], or null when there is none.
  String? _elidedFiller(String token, Lexicon lexicon) {
    final joined = token.indexOf("'") + 1;
    final elided = token.substring(0, joined).toLowerCase();
    return lexicon.fillers.contains(elided) ? token.substring(joined) : null;
  }

  /// Whether [tokens] hold, at [index], a conjunction and then a half: the
  /// "et demi" of "un kilo et demi".
  bool _addsHalf(List<String> tokens, int index, Lexicon lexicon) => switch ([
    for (final token in tokens.skip(index).take(2)) token.toLowerCase(),
  ]) {
    [final conjunction, final half] =>
      lexicon.conjunctions.contains(conjunction) &&
          lexicon.halves.contains(half),
    _ => false,
  };

  /// The half that [tokens] open with when a measure follows it, "half a
  /// kilo"; "half fat cheese" is a product.
  double? _measuredHalf(List<String> tokens, Lexicon lexicon) =>
      lexicon.halves.contains(tokens.firstOrNull?.toLowerCase()) &&
          (_measures(tokens.elementAtOrNull(1), lexicon) ||
              _articleBeforeMeasure(tokens, 1, lexicon))
      ? .5
      : null;

  /// Whether [token] measures out what is bought: "dozen", "kilo".
  bool _measures(String? token, Lexicon lexicon) =>
      token != null &&
      (lexicon.multipliers.containsKey(token.toLowerCase()) ||
          lexicon.units.containsKey(token.toLowerCase()));

  /// Whether [tokens] hold, from [index], a singular article and a word
  /// that measures out what is bought: "a dozen", "a kilo".
  bool _articleBeforeMeasure(List<String> tokens, int index, Lexicon lexicon) =>
      switch ([
        for (final token in tokens.skip(index).take(2)) token.toLowerCase(),
      ]) {
        [final article, final measure] =>
          lexicon.singularArticles.contains(article) &&
              (lexicon.multipliers.containsKey(measure) ||
                  lexicon.units.containsKey(measure)),
        _ => false,
      };

  /// The amount [token] says, or null when it says none. Nobody buys zero
  /// of something: "yaourt 0 %" names the yoghurt; nor an endless amount:
  /// "Infinity shampoo" names the shampoo.
  double? _amount(String token, Lexicon lexicon) {
    final amount =
        double.tryParse(token.replaceFirst(_count, '').replaceAll(',', '.')) ??
        lexicon.numbers[token.toLowerCase()];
    return amount != null && amount.isFinite && amount > 0 ? amount : null;
  }

  /// The words of [fragment]. A count written "x 2", "x2" or "2x" is the
  /// count "×2", and an amount written against its unit, "500g", is the
  /// amount and the unit.
  List<String> _tokens(String fragment, Lexicon lexicon) => [
    for (final token
        in fragment
            .replaceAll(RegExp(r'(?<!\S)[x×]\s*(?=\d)'), _count)
            .replaceAllMapped(
              RegExp(r'(?<!\S)(\d+(?:[.,]\d+)?)\s*[x×](?!\S)'),
              (count) => '$_count${count[1]}',
            )
            .split(RegExp(r'\s+'))
            .map((token) => token.replaceAll(RegExp(r'[.!?]+$'), ''))
            .where((token) => token.isNotEmpty))
      ..._unglued(token, lexicon),
  ];

  /// [token] as the amount and the unit written against it, "500g", or
  /// whole when what follows the figure is no unit: "7up".
  List<String> _unglued(String token, Lexicon lexicon) {
    final glued = RegExp(
      r'^(\d+(?:[.,]\d+)?)(\p{L}+)$',
      unicode: true,
    ).firstMatch(token);
    return glued != null && lexicon.units.containsKey(glued[2]!.toLowerCase())
        ? [glued[1]!, glued[2]!]
        : [token];
  }
}
