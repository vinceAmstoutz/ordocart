import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late AddSpokenItems addSpokenItems;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    addSpokenItems = AddSpokenItems(
      lists: lists,
      layouts: layouts,
      memory: memory,
      clock: FixedClock(DateTime(2026, 8, 30)),
      ids: SequentialIds(),
    );
  });

  Utterance said(String text) =>
      Utterance(text: text, language: SpokenLanguage.english);

  group('AddSpokenItems', () {
    test('opens no list when nothing was said', () async {
      await addSpokenItems(said('   '));

      expect(await lists.findOpen(), isNull);
    });

    test('opens a list named for the month when none is being shopped',
        () async {
      await addSpokenItems(said('milk'));

      final ShoppingList? open = await lists.findOpen();

      expect(open!.name, PeriodListName(month: 8, year: 2026));
    });

    test('puts what was said on that list', () async {
      await addSpokenItems(said('milk'));

      final ShoppingList open = (await lists.findOpen())!;

      expect(open.items.single.label, ItemLabel('milk'));
    });
  });
}
