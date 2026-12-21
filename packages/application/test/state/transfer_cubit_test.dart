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

  TransferCubit transfer() {
    final memory = InMemorySectionMemory();
    return TransferCubit(
      lists: lists,
      layouts: layouts,
      memory: memory,
      file: file,
      transaction: InMemoryTransaction(lists, layouts, memory),
      ids: SequentialIds(),
    );
  }

  group('TransferCubit', () {
    test('saves the lists to a file', () async {
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 12, year: 2026),
        ),
      );
      final cubit = transfer();
      addTearDown(cubit.close);

      await cubit.export();

      expect(file.saved!.lists.single.id, Id<ShoppingList>('l1'));
    });

    test('adds the lists of a file and says how many', () async {
      file.picked = Snapshot(
        lists: [
          ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 12, year: 2026),
          ),
        ],
        shops: const [],
      );
      final cubit = transfer();
      addTearDown(cubit.close);

      expect(await cubit.import(), (lists: 1, shops: 0));
    });
  });
}
