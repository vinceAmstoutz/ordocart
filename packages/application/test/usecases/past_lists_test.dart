import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late PastLists past;

  setUp(() {
    lists = InMemoryShoppingLists();
    past = PastLists(lists: lists);
  });

  ShoppingList listNumbered(int n) => ShoppingList.opened(
    id: Id<ShoppingList>('list$n'),
    name: PeriodListName(month: n, year: 2026),
  );

  group('past lists', () {
    test('are the finished trips, not the one being shopped', () async {
      await lists.save(listNumbered(1).close().list);
      await lists.save(listNumbered(2));

      expect((await past()).map((list) => list.id), [
        Id<ShoppingList>('list1'),
      ]);
    });
  });
}
