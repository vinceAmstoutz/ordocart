import 'package:domain/domain.dart';
import 'package:test/test.dart';

List<ParsedItem> _parse(
  String text, [
  SpokenLanguage language = SpokenLanguage.english,
]) => const UtteranceParser().parse(Utterance(text: text, language: language));

void main() {
  group('UtteranceParser', () {
    test('turns a single spoken word into one item', () {
      final items = _parse('bread');

      expect(items.single.label, ItemLabel('bread'));
    });

    test('assumes a single piece when no amount was spoken', () {
      expect(_parse('bread').single.quantity, Quantity.single);
    });

    test('understands nothing from silence', () {
      expect(_parse('   '), isEmpty);
    });

    test('splits two things joined by the spoken conjunction', () {
      final items = _parse('milk and bread');

      expect(items.map((i) => i.label.value), <String>['milk', 'bread']);
    });

    test('drops the asking that opens the next thing to buy', () {
      expect(_parse('milk and also bread').map((item) => item.label.value), [
        'milk',
        'bread',
      ]);
      expect(_parse('milk and can opener').map((item) => item.label.value), [
        'milk',
        'can opener',
      ]);
    });

    test('splits on a comma', () {
      final items = _parse('milk, bread, cheese');

      expect(items, hasLength(3));
    });

    test('takes a leading figure as the amount', () {
      final item = _parse('3 apples').single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('drops where the shopper said to put it', () {
      expect(_parse('add milk to the list').single.label, ItemLabel('milk'));
    });

    test('reads a zero as part of the name, not as an amount', () {
      final item = _parse(
        'yaourt 0 % de matière grasse',
        SpokenLanguage.french,
      ).single;

      expect(item.label, ItemLabel('yaourt 0 % de matière grasse'));
    });

    test('reads a figure too large to count as part of the name', () {
      for (final said in ['Infinity shampoo', '1e999 shampoo']) {
        final item = _parse(said).single;

        expect(item.label.value, said);
        expect(item.quantity, Quantity.single);
      }
    });

    test('keeps a figure in the name when only asking follows it', () {
      final item = _parse('7 up').single;

      expect(item.label.value, '7 up');
      expect(item.quantity, Quantity.single);
    });

    test('understands nothing more from asking said last', () {
      expect(_parse('milk and also').map((item) => item.label.value), ['milk']);
    });

    test('understands nothing from an amount followed only by courtesy', () {
      expect(_parse('2 please'), isEmpty);
    });

    test('takes a spelled-out number as the amount', () {
      final item = _parse('three apples').single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('takes a spelled-out number in the spoken language', () {
      final item = _parse('trois pommes', SpokenLanguage.french).single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('pommes'));
    });

    test('reads a number written with its accents', () {
      final item = _parse('fünf Äpfel', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(5, MeasurementUnit.piece));
    });

    test('takes a dozen as twelve', () {
      expect(_parse('a dozen eggs').single.quantity.amount, 12);
    });

    test('takes "une douzaine" as twelve', () {
      final item = _parse("une douzaine d'œufs", SpokenLanguage.french).single;

      expect(item.quantity.amount, 12);
      expect(item.label, ItemLabel('œufs'));
    });

    test('takes "una docena" as twelve', () {
      final item = _parse(
        'una docena de huevos',
        SpokenLanguage.spanish,
      ).single;

      expect(item.quantity.amount, 12);
      expect(item.label, ItemLabel('huevos'));
    });

    test('takes "ein Dutzend" as twelve', () {
      final item = _parse('ein Dutzend Eier', SpokenLanguage.german).single;

      expect(item.quantity.amount, 12);
      expect(item.label, ItemLabel('Eier'));
    });

    test('takes "two dozen" as twenty-four', () {
      expect(_parse('two dozen eggs').single.quantity.amount, 24);
    });

    test('takes "deux douzaines" as twenty-four', () {
      expect(
        _parse(
          "deux douzaines d'œufs",
          SpokenLanguage.french,
        ).single.quantity.amount,
        24,
      );
    });

    test('takes "dos docenas" as twenty-four', () {
      expect(
        _parse(
          'dos docenas de huevos',
          SpokenLanguage.spanish,
        ).single.quantity.amount,
        24,
      );
    });

    test('takes the word after the amount as its unit', () {
      final item = _parse('two litres milk').single;

      expect(item.quantity, Quantity(2, MeasurementUnit.litre));
      expect(item.label, ItemLabel('milk'));
    });

    test('reads a unit written against its amount', () {
      for (final (said, amount, unit) in [
        ('500g flour', 500.0, MeasurementUnit.gram),
        ('1,5kg pommes', 1.5, MeasurementUnit.kilogram),
      ]) {
        final item = _parse(said, SpokenLanguage.french).single;

        expect(item.quantity, Quantity(amount, unit), reason: said);
        expect(item.label.value, said.split(' ').last, reason: said);
      }
    });

    test('keeps a figure written against a word that is no unit', () {
      expect(_parse('7up').single.label.value, '7up');
    });

    test('reads an abbreviated unit', () {
      expect(
        _parse('500 g flour').single.quantity,
        Quantity(500, MeasurementUnit.gram),
      );
    });

    test('does not mistake the thing itself for a unit', () {
      final item = _parse('two apples').single;

      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('drops words that carry no meaning on a list', () {
      expect(_parse('two litres of milk').single.label, ItemLabel('milk'));
    });

    test('understands nothing from a fragment of only filler', () {
      expect(_parse('milk and some of the'), hasLength(1));
    });

    test('ignores the full stop a recogniser puts at the end', () {
      expect(_parse('milk.').single.label.value, 'milk');
    });

    test('drops the request said before what to buy', () {
      expect(
        _parse('il me faut des œufs', SpokenLanguage.french).single.label.value,
        'œufs',
      );
    });

    test('drops a request made of several words', () {
      expect(
        _parse("j'ai besoin de lait", SpokenLanguage.french).single.label.value,
        'lait',
      );
    });

    test('keeps what was asked for before the next thing to buy', () {
      expect(
        [
          for (final item in _parse('I need butter and some ham'))
            item.label.value,
        ],
        ['butter', 'ham'],
      );
    });

    test('drops the article "unos" before what to buy', () {
      expect(
        _parse('unos huevos', SpokenLanguage.spanish).single.label.value,
        'huevos',
      );
    });

    test('drops "s\'il te plaît" after what to buy', () {
      expect(
        _parse(
          "du lait s'il te plaît",
          SpokenLanguage.french,
        ).single.label.value,
        'lait',
      );
    });

    test('drops the verb said after what to buy in German', () {
      expect(
        _parse(
          'bitte Milch hinzufügen',
          SpokenLanguage.german,
        ).single.label.value,
        'Milch',
      );
    });

    test('drops a reminder not to forget what to buy', () {
      expect(
        _parse('no olvides el pan', SpokenLanguage.spanish).single.label.value,
        'pan',
      );
    });

    test('drops a reminder not to forget what to buy in German', () {
      expect(
        _parse(
          'vergiss das Brot nicht',
          SpokenLanguage.german,
        ).single.label.value,
        'Brot',
      );
    });

    test('drops "puis" before the next thing to buy', () {
      expect(
        [
          for (final item in _parse(
            'du lait et puis des œufs',
            SpokenLanguage.french,
          ))
            item.label.value,
        ],
        ['lait', 'œufs'],
      );
    });

    test('drops "avec" before what to buy', () {
      expect(
        _parse('avec des œufs', SpokenLanguage.french).single.label.value,
        'œufs',
      );
    });

    test('drops an article joined to the word by an apostrophe', () {
      expect(
        _parse("j'ai besoin d'œufs", SpokenLanguage.french).single.label.value,
        'œufs',
      );
    });

    test('drops the elided article of "de l\'"', () {
      expect(
        _parse("de l'huile", SpokenLanguage.french).single.label.value,
        'huile',
      );
    });

    test('reads a typographic apostrophe like a plain one', () {
      expect(
        _parse('j’ai besoin d’œufs', SpokenLanguage.french).single.label.value,
        'œufs',
      );
    });

    test('reads every apostrophe a keyboard writes like a plain one', () {
      for (final apostrophe in ['\u2018', '\u02BC']) {
        expect(
          _parse(
            'j${apostrophe}ai besoin d$apostropheœufs',
            SpokenLanguage.french,
          ).single.label.value,
          'œufs',
        );
      }
    });

    test('keeps what follows the article, however the request was put', () {
      expect(
        _parse(
          'est-ce que tu peux rajouter du lait',
          SpokenLanguage.french,
        ).single.label.value,
        'lait',
      );
    });

    test('keeps a product whose name holds an article', () {
      expect(
        _parse('sauce à la tomate', SpokenLanguage.french).single.label.value,
        'sauce à la tomate',
      );
    });

    test('keeps the small words inside a product after its amount', () {
      final item = _parse(
        '2 kilos de pommes de terre',
        SpokenLanguage.french,
      ).single;

      expect(item.label.value, 'pommes de terre');
      expect(item.quantity, Quantity(2, MeasurementUnit.kilogram));
    });

    test('starts a new item at each amount said after a product', () {
      expect(
        _parse(
          'pâte feuilletée 500 g gruyère 2 œufs',
          SpokenLanguage.french,
        ).map((item) => item.label.value),
        <String>['pâte feuilletée', 'gruyère', 'œufs'],
      );
    });

    test('reads a product the recogniser wrote as a homophone', () {
      final item = _parse('14 e', SpokenLanguage.french).single;

      expect(item.label.value, 'œufs');
      expect(item.quantity, Quantity(14, MeasurementUnit.piece));
    });

    test('reads eggs the recogniser wrote as "yeux"', () {
      expect(
        _parse('des yeux', SpokenLanguage.french).single.label.value,
        'œufs',
      );
    });

    test('keeps what follows the amount, however the request was put', () {
      final item = _parse(
        'il me faudrait vraiment 2 bananes',
        SpokenLanguage.french,
      ).single;

      expect(item.label.value, 'bananes');
      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
    });

    test('keeps what follows an elided article after a request', () {
      expect(
        _parse(
          "il nous faudrait plein d'oignons",
          SpokenLanguage.french,
        ).single.label.value,
        'oignons',
      );
    });

    test('reads an amount said after the product as its quantity', () {
      final item = _parse('lait 2 litres', SpokenLanguage.french).single;

      expect(item.label.value, 'lait');
      expect(item.quantity, Quantity(2, MeasurementUnit.litre));
    });

    test('keeps a bare figure said after the product in its name', () {
      final item = _parse('bière 1664', SpokenLanguage.french).single;

      expect(item.label.value, 'bière 1664');
      expect(item.quantity, Quantity.single);
    });

    test('reads "x 2" after the product as how many to buy', () {
      final item = _parse('poulet rôti x 2', SpokenLanguage.french).single;

      expect(item.label.value, 'poulet rôti');
      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
    });

    test('reads "x2" written after the product as how many to buy', () {
      final item = _parse('lardons x2', SpokenLanguage.french).single;

      expect(item.label.value, 'lardons');
      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
    });

    test('reads "2x" written before the product as how many to buy', () {
      final item = _parse('2x lardons', SpokenLanguage.french).single;

      expect(item.label.value, 'lardons');
      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
    });

    test('counts a bottle in Spanish', () {
      final item = _parse('una botella de vino', SpokenLanguage.spanish).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.bottle));
      expect(item.label, ItemLabel('vino'));
    });

    test('reads half a kilo in Spanish', () {
      final item = _parse(
        'medio kilo de tomates',
        SpokenLanguage.spanish,
      ).single;

      expect(item.quantity, Quantity(0.5, MeasurementUnit.kilogram));
      expect(item.label, ItemLabel('tomates'));
    });

    test('reads half a kilo', () {
      final item = _parse('half a kilo of mince').single;

      expect(item.quantity, Quantity(0.5, MeasurementUnit.kilogram));
      expect(item.label, ItemLabel('mince'));
    });

    test('skips only an article between an amount and its unit', () {
      final item = _parse('1 big bag of rice').single;

      expect(item.quantity, Quantity.single);
      expect(item.label, ItemLabel('big bag of rice'));
    });

    test('reads a kilo and a half in French', () {
      final item = _parse(
        'un kilo et demi de pommes de terre',
        SpokenLanguage.french,
      ).single;

      expect(item.quantity, Quantity(1.5, MeasurementUnit.kilogram));
      expect(item.label, ItemLabel('pommes de terre'));
    });

    test('keeps a half that measures nothing in the name', () {
      expect(
        _parse('half fat cheese').single.label,
        ItemLabel('half fat cheese'),
      );
    });

    test('keeps a half that measures nothing in a Spanish name', () {
      final item = _parse('pan medio integral', SpokenLanguage.spanish).single;

      expect(item.label, ItemLabel('pan medio integral'));
    });

    test('keeps a half that measures no amount in the name', () {
      final item = _parse('lait demi écrémé', SpokenLanguage.french).single;

      expect(item.label, ItemLabel('lait demi écrémé'));
    });

    test('starts another line at a half after a product', () {
      final items = _parse('2 kilos of rice and half a dozen eggs');

      expect(items.map((item) => item.label), [
        ItemLabel('rice'),
        ItemLabel('eggs'),
      ]);
    });

    test('adds a half only when a conjunction leads it', () {
      final item = _parse(
        'un litre de demi écrémé',
        SpokenLanguage.french,
      ).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.litre));
      expect(item.label, ItemLabel('demi écrémé'));
    });

    test('reads half a dozen in Spanish', () {
      final item = _parse(
        'media docena de huevos',
        SpokenLanguage.spanish,
      ).single;

      expect(item.quantity, Quantity(6, MeasurementUnit.piece));
      expect(item.label, ItemLabel('huevos'));
    });

    test('reads half a dozen', () {
      final item = _parse('half a dozen eggs').single;

      expect(item.quantity, Quantity(6, MeasurementUnit.piece));
      expect(item.label, ItemLabel('eggs'));
    });

    test('reads half a kilo in German', () {
      final item = _parse(
        'ein halbes Kilo Kartoffeln',
        SpokenLanguage.german,
      ).single;

      expect(item.quantity, Quantity(.5, MeasurementUnit.kilogram));
      expect(item.label, ItemLabel('Kartoffeln'));
    });

    test('halves the amount said before a half in German', () {
      final item = _parse(
        'zwei halbe Liter Milch',
        SpokenLanguage.german,
      ).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.litre));
      expect(item.label, ItemLabel('Milch'));
    });

    test('reads half a dozen in German', () {
      final item = _parse(
        'ein halbes Dutzend Eier',
        SpokenLanguage.german,
      ).single;

      expect(item.quantity, Quantity(6, MeasurementUnit.piece));
      expect(item.label, ItemLabel('Eier'));
    });

    test('keeps a half that measures nothing in a German name', () {
      final item = _parse('ein halbes Brot', SpokenLanguage.german).single;

      expect(item.quantity, Quantity.single);
      expect(item.label, ItemLabel('halbes Brot'));
    });

    test('counts a bottle in German', () {
      final item = _parse('eine Flasche Wein', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.bottle));
      expect(item.label, ItemLabel('Wein'));
    });

    test('counts a can in English', () {
      final item = _parse('two cans of tuna').single;

      expect(item.quantity, Quantity(2, MeasurementUnit.can));
      expect(item.label, ItemLabel('tuna'));
    });

    test('counts a can in Spanish', () {
      final item = _parse('una lata de atún', SpokenLanguage.spanish).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.can));
      expect(item.label, ItemLabel('atún'));
    });

    test('counts a can in German', () {
      final item = _parse('eine Dose Thunfisch', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.can));
      expect(item.label, ItemLabel('Thunfisch'));
    });

    test('counts a jar in English', () {
      final item = _parse('a jar of jam').single;

      expect(item.quantity, Quantity(1, MeasurementUnit.jar));
      expect(item.label, ItemLabel('jam'));
    });

    test('counts a jar in Spanish', () {
      final item = _parse('un tarro de miel', SpokenLanguage.spanish).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.jar));
      expect(item.label, ItemLabel('miel'));
    });

    test('counts a jar in German', () {
      final item = _parse('ein Glas Honig', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.jar));
      expect(item.label, ItemLabel('Honig'));
    });

    test('counts a bag in English', () {
      final item = _parse('a bag of crisps').single;

      expect(item.quantity, Quantity(1, MeasurementUnit.bag));
      expect(item.label, ItemLabel('crisps'));
    });

    test('counts a bag in Spanish', () {
      final item = _parse(
        'una bolsa de patatas fritas',
        SpokenLanguage.spanish,
      ).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.bag));
      expect(item.label, ItemLabel('patatas fritas'));
    });

    test('counts a bag in German', () {
      final item = _parse('ein Beutel Chips', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(1, MeasurementUnit.bag));
      expect(item.label, ItemLabel('Chips'));
    });

    test('counts a box as a pack', () {
      final item = _parse('a box of cereal').single;

      expect(item.quantity, Quantity(1, MeasurementUnit.pack));
      expect(item.label, ItemLabel('cereal'));
    });

    test('keeps a unit word that names part of the thing', () {
      final item = _parse('a bottle opener').single;

      expect(item.label, ItemLabel('bottle opener'));
      expect(item.quantity, Quantity.single);
    });

    test('keeps a unit word asked for alone', () {
      expect(_parse('a bottle').single.label.value, 'bottle');
    });

    test('keeps a unit word that also asks when it names the thing', () {
      expect(_parse('can opener').single.label.value, 'can opener');
      expect(_parse('can you add milk').single.label.value, 'milk');
    });

    test('counts a unit word that nothing follows as the thing', () {
      final item = _parse('two bottles please').single;

      expect(item.label.value, 'bottles');
      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
    });

    test('keeps a unit word that no amount comes before', () {
      expect(_parse('packet soup').single.label.value, 'packet soup');
    });
  });

  group('UtteranceParser with the products it knows', () {
    const catalogue = ProductCatalogue(
      <SpokenLanguage, Map<String, SeededSection>>{
        SpokenLanguage.french: <String, SeededSection>{
          'lait': SeededSection.dairy,
          'pain': SeededSection.bakery,
          'pain de mie': SeededSection.bakery,
          'café': SeededSection.dryGoods,
          'tomate': SeededSection.produce,
          'huile': SeededSection.dryGoods,
          'œufs': SeededSection.dairy,
          'champignons': SeededSection.produce,
          'bananes': SeededSection.produce,
        },
      },
    );

    List<String> labels(String text) => [
      for (final item in const UtteranceParser(
        catalogue: catalogue,
      ).parse(Utterance(text: text, language: SpokenLanguage.french)))
        item.label.value,
    ];

    test('starts a new line at each product said in a row', () {
      expect(labels('lait pain'), ['lait', 'pain']);
    });

    test('keeps a typed name of several products whole', () {
      const typed = ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.french: <String, SeededSection>{
            'glace': SeededSection.frozen,
            'vanille': SeededSection.dryGoods,
            'sandwich': SeededSection.bakery,
            'jambon': SeededSection.butcher,
            'beurre': SeededSection.dairy,
          },
          SpokenLanguage.english: <String, SeededSection>{
            'rice': SeededSection.dryGoods,
            'cakes': SeededSection.bakery,
            'tuna': SeededSection.dryGoods,
            'salad': SeededSection.produce,
          },
        },
      );
      List<String> typedLabels(String text, SpokenLanguage language) => [
        for (final item in const UtteranceParser(
          catalogue: typed,
        ).parse(Utterance(text: text, language: language, typed: true)))
          item.label.value,
      ];

      expect(typedLabels('glace vanille', SpokenLanguage.french), [
        'glace vanille',
      ]);
      expect(typedLabels('sandwich jambon beurre', SpokenLanguage.french), [
        'sandwich jambon beurre',
      ]);
      expect(typedLabels('rice cakes, tuna salad', SpokenLanguage.english), [
        'rice cakes',
        'tuna salad',
      ]);
    });

    test('keeps a brand said right after its product on its line', () {
      const branded = ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.french: <String, SeededSection>{
            'jambon': SeededSection.butcher,
            'herta': SeededSection.butcher,
          },
        },
        brands: <SpokenLanguage, Set<String>>{
          SpokenLanguage.french: <String>{'herta'},
        },
      );

      final items = const UtteranceParser(catalogue: branded).parse(
        const Utterance(text: 'jambon herta', language: SpokenLanguage.french),
      );

      expect([for (final item in items) item.label.value], ['jambon herta']);
    });

    test('starts a new line at a product misspelt in the singular', () {
      expect(labels('champigon banane'), ['champigon', 'banane']);
    });

    test('starts a new line at an article before another product', () {
      expect(labels('lait le pain'), ['lait', 'pain']);
    });

    test('starts a new line at "de la" before another product', () {
      expect(labels('lait de la tomate'), ['lait', 'tomate']);
    });

    test('knows a product said with an elided article', () {
      expect(labels("de l'huile du lait"), ['huile', 'lait']);
    });

    test('starts a new line at "de l\'" before another product', () {
      expect(labels("lait de l'huile"), ['lait', 'huile']);
    });

    test('keeps an article after a word that is not a partitive', () {
      expect(labels('café sans la tomate'), ['café sans la tomate']);
    });

    test('keeps a partitive said last', () {
      expect(labels('lait de'), ['lait']);
    });

    test('knows a product the recogniser wrote as a homophone', () {
      expect(labels('lait eux'), ['lait', 'œufs']);
    });

    test('keeps an article that a word it does not know follows', () {
      expect(labels('café le moins cher'), ['café le moins cher']);
    });

    test('keeps an article that follows a word it does not know', () {
      expect(labels('sauce à la tomate'), ['sauce à la tomate']);
    });

    test('never splits at a word it does not know', () {
      expect(labels('café au lait'), ['café au lait']);
    });

    test('keeps the longest name it knows whole', () {
      expect(labels('pain de mie lait'), ['pain de mie', 'lait']);
    });

    test('writes one product as the catalogue does when one is asked', () {
      expect(labels('du laits'), ['lait']);
    });

    test('keeps a product said bare after the request', () {
      expect(labels('il me faut tomate pour la sauce'), [
        'tomate pour la sauce',
      ]);
    });

    test('keeps a name of several words as it was said', () {
      expect(labels('du café au lait'), ['café au lait']);
    });

    test('keeps the last letter of a name the catalogue lacks', () {
      expect(labels('du riz'), ['riz']);
    });

    test('keeps an amount with the product said after it', () {
      final items = const UtteranceParser(catalogue: catalogue).parse(
        const Utterance(
          text: '2 litres lait pain',
          language: SpokenLanguage.french,
        ),
      );

      expect(items.first.quantity, Quantity(2, MeasurementUnit.litre));
      expect([for (final item in items) item.label.value], ['lait', 'pain']);
    });
  });
}
