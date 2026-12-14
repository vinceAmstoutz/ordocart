import 'package:domain/domain.dart';
import 'package:test/test.dart';

StoreSection _section(String id, String name) =>
    StoreSection(id: Id<StoreSection>(id), name: SectionName(name));

StoreLayout _layout() => StoreLayout(
  id: Id<StoreLayout>('l1'),
  name: SectionName('Corner shop'),
  sections: <StoreSection>[
    _section('produce', 'produce'),
    _section('bakery', 'bakery'),
    _section('frozen', 'frozen'),
  ],
);

ShoppingItem _item(String id, String label, {String? section}) {
  final item = ShoppingItem.pending(
    id: Id<ShoppingItem>(id),
    label: ItemLabel(label),
  );
  return section == null ? item : item.filedUnder(Id<StoreSection>(section));
}

List<String> _labels(List<ShoppingItem> items) =>
    items.map((item) => item.label.value).toList();

void main() {
  group('WalkingOrder', () {
    test('sorts items into the order the sections are walked', () {
      final sorted = WalkingOrder(_layout()).sort(<ShoppingItem>[
        _item('i1', 'peas', section: 'frozen'),
        _item('i2', 'apples', section: 'produce'),
        _item('i3', 'baguette', section: 'bakery'),
      ]);

      expect(_labels(sorted), <String>['apples', 'baguette', 'peas']);
    });

    test('puts items with no section at the end', () {
      final sorted = WalkingOrder(_layout()).sort(<ShoppingItem>[
        _item('i1', 'batteries'),
        _item('i2', 'apples', section: 'produce'),
      ]);

      expect(_labels(sorted), <String>['apples', 'batteries']);
    });

    test('puts items filed under another shop at the end', () {
      final sorted = WalkingOrder(_layout()).sort(<ShoppingItem>[
        _item('i1', 'screws', section: 'hardware'),
        _item('i2', 'apples', section: 'produce'),
      ]);

      expect(_labels(sorted), <String>['apples', 'screws']);
    });

    test('keeps the order things were added within one section', () {
      final sorted = WalkingOrder(_layout()).sort(<ShoppingItem>[
        _item('i1', 'apples', section: 'produce'),
        _item('i2', 'pears', section: 'produce'),
        _item('i3', 'plums', section: 'produce'),
      ]);

      expect(_labels(sorted), <String>['apples', 'pears', 'plums']);
    });

    test('keeps the order things were added on lists too long to sort '
        'by insertion', () {
      final labels = <String>[for (var n = 0; n < 100; n++) 'item $n'];

      final sorted = WalkingOrder(_layout()).sort(<ShoppingItem>[
        for (final (index, label) in labels.indexed)
          _item('i$index', label, section: 'produce'),
      ]);

      expect(_labels(sorted), labels);
    });
  });
}
