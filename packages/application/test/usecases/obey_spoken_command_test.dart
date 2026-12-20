import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late ObeySpokenCommand obey;

  setUp(() async {
    lists = InMemoryShoppingLists();
    final layouts = InMemoryStoreLayouts();
    const catalogue = ProductCatalogue(
      <SpokenLanguage, Map<String, SeededSection>>{},
    );
    obey = ObeySpokenCommand(
      lists: lists,
      layouts: layouts,
      catalogue: catalogue,
      add: AddSpokenItems(
        lists: lists,
        layouts: layouts,
        memory: InMemorySectionMemory(),
        clock: FixedClock(DateTime(2026, 12, 19)),
        ids: SequentialIds(),
        catalogue: catalogue,
      ),
    );
    await lists.save(
      ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 12, year: 2026),
          )
          .add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('milk'),
              label: ItemLabel('milk'),
            ),
          )
          .add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('bread'),
              label: ItemLabel('bread'),
            ),
          ),
    );
  });

  Future<List<ShoppingItem>> items() async =>
      (await lists.findOpen()).single.items;

  Future<void> say(String text) =>
      obey(Utterance(text: text, language: SpokenLanguage.english));

  group('a spoken command', () {
    test('takes off the list what the shopper says to remove', () async {
      await say('remove the milk');

      expect((await items()).map((item) => item.label), <ItemLabel>[
        ItemLabel('bread'),
      ]);
    });

    test('ticks off what the shopper says they found', () async {
      await say('got the milk');

      expect((await items()).first.status, ItemStatus.inBasket);
    });

    test('ticks off what the recogniser punctuated', () async {
      await say('Got, the milk.');

      expect((await items()).first.status, ItemStatus.inBasket);
    });

    test('unticks what the shopper says to untick', () async {
      await say('got the milk');

      await say('untick the milk');

      expect((await items()).first.status, ItemStatus.pending);
    });

    test('adds what is said without a command', () async {
      await say('eggs');

      expect((await items()).last.label, ItemLabel('eggs'));
    });

    test(
      'leaves the list as it is when told to remove what it lacks',
      () async {
        await say('remove the eggs');

        expect(await items(), hasLength(2));
      },
    );

    test('does nothing when no list is being shopped', () async {
      await lists.save((await lists.findOpen()).single.close().list);

      await say('remove the milk');

      expect(await lists.findOpen(), isEmpty);
    });
  });
}
