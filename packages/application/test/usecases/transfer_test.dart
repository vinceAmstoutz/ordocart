import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late KeptFile file;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    file = KeptFile();
  });

  ShoppingList listNumbered(int n) => ShoppingList.opened(
    id: Id<ShoppingList>('list$n'),
    name: PeriodListName(month: n, year: 2026),
  );

  StoreLayout shopCalled(String name) => StoreLayout(
    id: Id<StoreLayout>(name),
    name: SectionName(name),
    sections: const <StoreSection>[],
  );

  group('ExportEverything', () {
    test('saves every list and every shop to the file', () async {
      await lists.save(listNumbered(1));
      await layouts.save(shopCalled('Market'));

      await ExportEverything(lists: lists, layouts: layouts, file: file)();

      expect(file.saved!.lists.single.id, Id<ShoppingList>('list1'));
      expect(file.saved!.shops.single.id, Id<StoreLayout>('Market'));
    });
  });
}
