import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late CloseTrip closeTrip;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    closeTrip = CloseTrip(
      lists: lists,
      layouts: layouts,
      clock: FixedClock(DateTime(2026, 9, 2)),
      ids: SequentialIds(),
    );
  });

  Future<void> givenAnOpenListWhere({
    required bool somethingWasMissing,
    Id<StoreLayout>? shopId,
  }) async {
    var list =
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 8, year: 2026),
          shopId: shopId,
        ).add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('i1'),
            label: ItemLabel('capers'),
          ),
        );
    list = somethingWasMissing
        ? list.markNotStocked(Id<ShoppingItem>('i1'))
        : list.pickUp(Id<ShoppingItem>('i1'));
    await lists.save(list);
  }

  group('CloseTrip', () {
    test('opens a new list holding what the shop did not have', () async {
      await givenAnOpenListWhere(somethingWasMissing: true);

      await closeTrip();

      final next = (await lists.findOpen()).single;
      expect(next.items.single.label, ItemLabel('capers'));
      expect(next.items.single.status, ItemStatus.pending);
    });

    test('carries the note of what the shop did not have', () async {
      await givenAnOpenListWhere(somethingWasMissing: true);
      final open = (await lists.findOpen()).single;
      await lists.save(open.note(Id<ShoppingItem>('i1'), 'non-pareil'));

      await closeTrip();

      expect((await lists.findOpen()).single.items.single.note, 'non-pareil');
    });

    test('carries the leftovers to the next list for the same shop', () async {
      final market = StoreLayout(
        id: Id<StoreLayout>('market'),
        name: SectionName('Market'),
        sections: const <StoreSection>[],
      );
      await layouts.save(market);
      await layouts.activate(market.id);
      await givenAnOpenListWhere(somethingWasMissing: true, shopId: market.id);

      await closeTrip();

      expect((await lists.findOpen()).single.shopId, market.id);
    });

    test('names the new list for the month it was opened in', () async {
      await givenAnOpenListWhere(somethingWasMissing: true);

      await closeTrip();

      expect(
        (await lists.findOpen()).single.name,
        PeriodListName(month: 9, year: 2026),
      );
    });

    test('opens nothing when the trip wanted for nothing', () async {
      await givenAnOpenListWhere(somethingWasMissing: false);

      await closeTrip();

      expect(await lists.findOpen(), isEmpty);
    });

    test('hands back the list as it was, to undo finishing', () async {
      await givenAnOpenListWhere(somethingWasMissing: true);

      final trip = await closeTrip();

      expect(trip.list.status, ListStatus.open);
      expect(trip.carried, (await lists.findOpen()).single);
    });

    test('hands back no carried list when nothing was left over', () async {
      await givenAnOpenListWhere(somethingWasMissing: false);

      final trip = await closeTrip();

      expect(trip.list.id, Id<ShoppingList>('l1'));
      expect(trip.carried, isNull);
    });

    test('refuses when no list is being shopped', () async {
      expect(closeTrip.call, throwsA(isA<NoListBeingShopped>()));
    });

    test('finishes nothing when the leftovers cannot be carried', () async {
      await givenAnOpenListWhere(somethingWasMissing: true);
      lists.unwritable = Id<ShoppingList>('id-1');

      await expectLater(closeTrip.call, throwsStateError);

      expect((await lists.findOpen()).single.id, Id<ShoppingList>('l1'));
    });
  });
}
