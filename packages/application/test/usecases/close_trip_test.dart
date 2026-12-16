import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late CloseTrip closeTrip;

  setUp(() {
    lists = InMemoryShoppingLists();
    closeTrip = CloseTrip(
      lists: lists,
      layouts: InMemoryStoreLayouts(),
      clock: FixedClock(DateTime(2026, 9, 2)),
      ids: SequentialIds(),
    );
  });

  Future<void> givenAnOpenListWhere({required bool somethingWasMissing}) async {
    var list =
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 8, year: 2026),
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

    test('refuses when no list is being shopped', () async {
      expect(closeTrip.call, throwsA(isA<NoListBeingShopped>()));
    });
  });
}
