import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late ReopenTrip reopenTrip;

  final finished = ShoppingList.opened(
    id: Id<ShoppingList>('finished'),
    name: PeriodListName(month: 8, year: 2026),
  );
  final carried = ShoppingList.opened(
    id: Id<ShoppingList>('carried'),
    name: PeriodListName(month: 9, year: 2026),
  );

  setUp(() async {
    lists = InMemoryShoppingLists();
    reopenTrip = ReopenTrip(lists: lists);
    await lists.save(finished.close().list);
  });

  group('ReopenTrip', () {
    test('opens the finished list again, as it was', () async {
      await reopenTrip(FinishedTrip(list: finished));

      expect(await lists.findOpen(), <ShoppingList>[finished]);
    });

    test('drops the list the leftovers were carried to', () async {
      await lists.save(carried);

      await reopenTrip(FinishedTrip(list: finished, carried: carried));

      expect(await lists.findAll(), <ShoppingList>[finished]);
    });
  });
}
