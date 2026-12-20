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
          .markNotStocked(card),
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
  );
}

/// Everything a snapshot holds, spelled out a line at a time so two can be
/// compared.
List<String> _spelled(Snapshot snapshot) => [
  for (final list in snapshot.lists) ...[
    'list ${list.id.value} ${list.status.name} in ${list.shopId?.value} '
        '${switch (list.name) {
          PeriodListName(:final month, :final year) => 'period $month/$year',
          CustomListName(:final value) => 'named $value',
        }}',
    for (final item in list.items)
      '  item ${item.id.value} ${item.label.value} ${item.quantity.amount} '
          '${item.quantity.unit.name} ${item.status.name} '
          'in ${item.sectionId?.value}',
  ],
  for (final shop in snapshot.shops) ...[
    'shop ${shop.id.value} ${shop.name.value}',
    for (final section in shop.sections)
      '  aisle ${section.id.value} ${section.name.value} '
          'from ${section.seededFrom?.name}',
  ],
];

void main() {
  group('SnapshotJson', () {
    test('reads back everything it wrote', () {
      final snapshot = _everything();

      final read = SnapshotJson.decode(SnapshotJson.encode(snapshot));

      expect(_spelled(read), _spelled(snapshot));
    });

    for (final (kind, text) in [
      ('text that is not JSON', 'milk, eggs'),
      ('JSON of another shape', '[1, 2]'),
      ('a file of another version', '{"version": 2, "shops": [], "lists": []}'),
      ('a file missing its lists', '{"version": 1, "shops": []}'),
    ]) {
      test('refuses $kind', () {
        expect(() => SnapshotJson.decode(text), throwsFormatException);
      });
    }
  });
}
