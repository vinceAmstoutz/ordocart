import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

/// A snapshot with one of everything a file has to carry.
Snapshot _everything() {
  final milk = Id<ShoppingItem>('milk');
  final card = Id<ShoppingItem>('card');
  return Snapshot(
    lists: [
      ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 12, year: 2026),
            shopId: Id<StoreLayout>('s1'),
          )
          .add(
            ShoppingItem.pending(
              id: milk,
              label: ItemLabel('milk'),
              quantity: Quantity(1.5, MeasurementUnit.litre),
              sectionId: Id<StoreSection>('dairy'),
            ),
          )
          .add(ShoppingItem.pending(id: card, label: ItemLabel('card')))
          .pickUp(milk)
          .markNotStocked(card)
          .note(milk, 'oat, 1 L'),
      ShoppingList.opened(
        id: Id<ShoppingList>('l0'),
        name: CustomListName('Party'),
      ).close().list,
    ],
    shops: [
      StoreLayout(
        id: Id<StoreLayout>('s1'),
        name: SectionName('Market'),
        sections: [
          StoreSection(
            id: Id<StoreSection>('dairy'),
            name: SectionName('Dairy'),
            seededFrom: SeededSection.dairy,
          ),
          StoreSection(
            id: Id<StoreSection>('cards'),
            name: SectionName('Cards'),
          ),
        ],
      ),
    ],
    aisles: [
      RememberedAisle(
        label: ItemLabel('milk'),
        sectionId: Id<StoreSection>('dairy'),
        layoutId: Id<StoreLayout>('s1'),
      ),
    ],
  );
}

/// Everything a snapshot holds, spelled out a line at a time so two can be
/// compared.
List<String> _spelled(Snapshot snapshot) => [
  for (final list in snapshot.lists) ...[
    _listLine(list),
    for (final item in list.items) _itemLine(item),
  ],
  for (final shop in snapshot.shops) ...[
    'shop ${shop.id.value} ${shop.name.value}',
    for (final section in shop.sections) _aisleLine(section),
  ],
  for (final aisle in snapshot.aisles)
    [
      'learned',
      aisle.label.value,
      'in',
      aisle.sectionId.value,
      'of',
      aisle.layoutId.value,
    ].join(' '),
];

String _listLine(ShoppingList list) {
  final name = switch (list.name) {
    PeriodListName(:final month, :final year) => 'period $month/$year',
    CustomListName(:final value) => 'named $value',
  };
  return 'list ${list.id.value} ${list.status.name} '
      'in ${list.shopId?.value} $name';
}

String _itemLine(ShoppingItem item) =>
    '  item ${item.id.value} ${item.label.value} ${item.quantity.amount} '
    '${item.quantity.unit.name} ${item.status.name} '
    'in ${item.sectionId?.value} noted ${item.note}';

String _aisleLine(StoreSection section) =>
    '  aisle ${section.id.value} ${section.name.value} '
    'from ${section.seededFrom?.name}';

void main() {
  group('SnapshotJson', () {
    test('reads back everything it wrote', () {
      final snapshot = _everything();

      final read = SnapshotJson.decode(SnapshotJson.encode(snapshot));

      expect(_spelled(read), _spelled(snapshot));
    });

    test('reads a file written before notes were kept', () {
      const text =
          '{"version": 1, "shops": [], "lists": [{"id": "l1", '
          '"status": "open", "month": 12, "year": 2026, "items": [{"id": '
          '"i1", "label": "milk", "amount": 1, "unit": "piece", '
          '"status": "pending"}]}]}';

      expect(SnapshotJson.decode(text).lists.single.items.single.note, isNull);
    });

    test('tells a file made by a newer app from one it never made', () {
      expect(
        () => SnapshotJson.decode('{"version": 2, "shops": [], "lists": []}'),
        throwsA(isA<NewerSnapshot>()),
      );
      expect(
        () => SnapshotJson.decode('{"version": 0, "shops": [], "lists": []}'),
        throwsA(isNot(isA<NewerSnapshot>())),
      );
    });

    test('writes an amount too large to write as one', () {
      final snapshot = Snapshot(
        lists: [
          ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 12, year: 2026),
          ).add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('shampoo'),
              label: ItemLabel('shampoo'),
              quantity: Quantity(double.infinity, MeasurementUnit.bottle),
            ),
          ),
        ],
        shops: const [],
      );

      final read = SnapshotJson.decode(SnapshotJson.encode(snapshot));

      final quantity = read.lists.single.items.single.quantity;
      expect(quantity.amount, 1);
      expect(quantity.unit, MeasurementUnit.bottle);
    });

    test('reads a file written before learned aisles were kept', () {
      const text = '{"version": 1, "shops": [], "lists": []}';

      expect(SnapshotJson.decode(text).aisles, isEmpty);
    });

    for (final (kind, text) in [
      ('text that is not JSON', 'milk, eggs'),
      ('JSON of another shape', '[1, 2]'),
      ('a file of another version', '{"version": 2, "shops": [], "lists": []}'),
      ('a file missing its lists', '{"version": 1, "shops": []}'),
      (
        'a learned aisle without its shop',
        '{"version": 1, "shops": [], "lists": [], '
            '"aisles": [{"label": "milk", "sectionId": "dairy"}]}',
      ),
      (
        'a shop without an id',
        '{"version": 1, "lists": [], '
            '"shops": [{"id": "", "name": "Market", "sections": []}]}',
      ),
      (
        'a list of a thirteenth month',
        '{"version": 1, "shops": [], "lists": [{"id": "l1", '
            '"status": "open", "month": 13, "year": 2026, "items": []}]}',
      ),
      (
        'an item wanted zero times',
        '{"version": 1, "shops": [], "lists": [{"id": "l1", '
            '"status": "open", "month": 12, "year": 2026, "items": [{"id": '
            '"i1", "label": "milk", "amount": 0, "unit": "piece", '
            '"status": "pending"}]}]}',
      ),
    ]) {
      test('refuses $kind', () {
        expect(() => SnapshotJson.decode(text), throwsFormatException);
      });
    }
  });
}
