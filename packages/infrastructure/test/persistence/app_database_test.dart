import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  group('AppDatabase', () {
    test('opens an empty store held in memory', () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);

      expect(await DriftShoppingLists(database).findAll(), isEmpty);
    });
  });
}
