import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftShoppingLists lists;
  late DriftTransaction transaction;

  setUp(() {
    database = AppDatabase.inMemory();
    lists = DriftShoppingLists(database);
    transaction = DriftTransaction(database);
  });

  tearDown(() => database.close());

  ShoppingList listNumbered(int n) => ShoppingList.opened(
    id: Id<ShoppingList>('l$n'),
    name: PeriodListName(month: n, year: 2026),
  );

  group('DriftTransaction', () {
    test('keeps every change of work that ends well', () async {
      final saved = await transaction.run(() async {
        await lists.save(listNumbered(1));
        await lists.save(listNumbered(2));
        return 2;
      });

      expect(saved, 2);
      expect(await lists.findAll(), hasLength(2));
    });

    test('undoes every change of work that fails', () async {
      final failing = transaction.run<void>(() async {
        await lists.save(listNumbered(1));
        throw StateError('disk full');
      });

      await expectLater(failing, throwsStateError);
      expect(await lists.findAll(), isEmpty);
    });
  });
}
