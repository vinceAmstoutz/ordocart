import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftSectionMemory memory;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    memory = DriftSectionMemory(database);
  });

  tearDown(() => database.close());

  group('DriftSectionMemory', () {
    test('recalls the aisle a thing was filed under', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('s1'),
      );

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('s1')),
        Id<StoreSection>('dairy'),
      );
    });
  });
}
