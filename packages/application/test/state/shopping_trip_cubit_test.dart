import 'dart:async';

import 'package:application/application.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late ScriptedSpeech speech;
  late RecordedShortcuts shortcuts;
  late RecordedSharing sharing;
  late RecordedHomeScreen homeScreen;
  late OfferedShares shares;
  late RecordedScreen screen;
  late RecordedSpeaker speaker;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    speech = ScriptedSpeech();
    shortcuts = RecordedShortcuts();
    sharing = RecordedSharing();
    homeScreen = RecordedHomeScreen();
    shares = OfferedShares();
    screen = RecordedScreen();
    speaker = RecordedSpeaker();
  });

  ShoppingTripCubit trip({
    ProductCatalogue catalogue = const ProductCatalogue(
      <SpokenLanguage, Map<String, SeededSection>>{},
    ),
  }) => ShoppingTripCubit(
    lists: lists,
    layouts: layouts,
    memory: InMemorySectionMemory(),
    clock: FixedClock(DateTime(2026, 12, 14)),
    ids: SequentialIds(),
    catalogue: catalogue,
    speech: speech,
    shortcuts: shortcuts,
    sharing: sharing,
    homeScreen: homeScreen,
    shares: shares,
    screen: screen,
    speaker: speaker,
  );

  Future<void> seedMilk() => lists.save(
    ShoppingList.opened(
      id: Id<ShoppingList>('l1'),
      name: PeriodListName(month: 12, year: 2026),
    ).add(
      ShoppingItem.pending(
        id: Id<ShoppingItem>('milk'),
        label: ItemLabel('milk'),
      ),
    ),
  );

  Future<void> seedMilkAndBread() => lists.save(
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

  Matcher milkIs(ItemStatus status) => isA<TripState>().having(
    (state) => state.items.single.status,
    'milk',
    status,
  );

  group('ShoppingTripCubit', () {
    blocTest<ShoppingTripCubit, TripState>(
      'shows that no list is being shopped yet',
      build: trip,
      act: (cubit) => cubit.load(),
      expect: () => <Matcher>[
        isA<TripState>()
            .having((state) => state.list, 'list', isNull)
            .having((state) => state.isLoading, 'isLoading', isFalse),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'suggests what past lists held',
      build: trip,
      setUp: () async {
        await seedMilk();
        await lists.save((await lists.findOpen()).single.close().list);
      },
      act: (cubit) => cubit.load(),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.suggestions,
          'suggestions',
          <ItemLabel>[ItemLabel('milk')],
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'puts what the shopper typed on the list',
      build: trip,
      act: (cubit) => cubit.type('milk and bread', SpokenLocale.englishUs),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.map((item) => item.label.value),
          'items',
          <String>['milk', 'bread'],
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'corrects an item to what the shopper typed',
      build: trip,
      act: (cubit) async {
        await cubit.type('milk', SpokenLocale.englishUs);
        await cubit.correct(
          cubit.state.items.single.id,
          '2 L oat milk',
          SpokenLocale.englishUs,
        );
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.map(
            (item) => (item.label.value, item.quantity.amount),
          ),
          'items',
          <(String, double)>[('oat milk', 2)],
        ),
      ],
    );

    group('with products it knows run together', () {
      const riceAndCakes = ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.english: <String, SeededSection>{
            'rice': SeededSection.dryGoods,
            'cakes': SeededSection.bakery,
          },
        },
      );
      Iterable<String> labels(ShoppingTripCubit cubit) =>
          cubit.state.items.map((item) => item.label.value);

      test('keeps a typed name of several products whole', () async {
        final cubit = trip(catalogue: riceAndCakes);

        await cubit.type('rice cakes', SpokenLocale.englishUs);

        expect(labels(cubit), ['rice cakes']);
      });

      test('keeps a correction of several products whole', () async {
        final cubit = trip(catalogue: riceAndCakes);
        await cubit.type('rice', SpokenLocale.englishUs);

        await cubit.correct(
          cubit.state.items.single.id,
          'rice cakes',
          SpokenLocale.englishUs,
        );

        expect(labels(cubit), ['rice cakes']);
      });

      test('parts the products the shopper said in a row', () async {
        speech.heard = 'rice cakes';
        final cubit = trip(catalogue: riceAndCakes);

        await cubit.listen(SpokenLocale.englishUs);

        expect(labels(cubit), ['rice', 'cakes']);
      });
    });

    blocTest<ShoppingTripCubit, TripState>(
      'renames the list the way the shopper wants',
      build: trip,
      act: (cubit) async {
        await cubit.type('milk', SpokenLocale.englishUs);
        await cubit.rename(CustomListName('Party'));
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.list?.name,
          'name',
          CustomListName('Party'),
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'keeps a list of its own for each shop',
      build: trip,
      setUp: () async {
        for (final shop in ['market', 'bakery']) {
          await layouts.save(
            StoreLayout(
              id: Id<StoreLayout>(shop),
              name: SectionName(shop),
              sections: const <StoreSection>[],
            ),
          );
        }
      },
      act: (cubit) async {
        await layouts.activate(Id<StoreLayout>('market'));
        await cubit.type('milk', SpokenLocale.englishUs);
        await layouts.activate(Id<StoreLayout>('bakery'));
        await cubit.type('bread', SpokenLocale.englishUs);
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.map((item) => item.label.value),
          'items',
          <String>['bread'],
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      "moves an item to another shop's list",
      build: trip,
      setUp: () async {
        for (final shop in ['market', 'bakery']) {
          await layouts.save(
            StoreLayout(
              id: Id<StoreLayout>(shop),
              name: SectionName(shop),
              sections: const <StoreSection>[],
            ),
          );
        }
        await layouts.activate(Id<StoreLayout>('market'));
      },
      act: (cubit) async {
        await cubit.type('milk and bread', SpokenLocale.englishUs);
        final bread = cubit.state.items.last.id;
        await cubit.moveTo(
          bread,
          Id<StoreLayout>('bakery'),
          SpokenLocale.englishUs,
        );
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.map((item) => item.label.value),
          'items',
          <String>['milk'],
        ),
      ],
      verify: (_) async {
        final bakery = (await lists.findOpen()).singleWhere(
          (list) => list.shopId == Id<StoreLayout>('bakery'),
        );
        expect(bakery.items.single.label, ItemLabel('bread'));
      },
    );

    blocTest<ShoppingTripCubit, TripState>(
      'puts what the shopper said on the list',
      build: trip,
      setUp: () => speech.heard = 'milk and bread',
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.isListening,
          'listening',
          isTrue,
        ),
        isA<TripState>().having(
          (state) => state.items.map((item) => item.label.value),
          'items',
          <String>['milk', 'bread'],
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'stops listening without a list when nothing was heard',
      build: trip,
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>()
            .having((state) => state.isListening, 'listening', isFalse)
            .having((state) => state.list, 'list', isNull),
      ],
    );

    test('keeps the screen on from the first item in the basket', () async {
      await seedMilkAndBread();
      final cubit = trip();
      await pumpEventQueue();

      await cubit.pickUp(Id<ShoppingItem>('milk'));
      await pumpEventQueue();

      expect(screen.requests, <bool>[true]);
      await cubit.close();
    });

    test('lets the screen sleep once nothing is left to find', () async {
      await seedMilkAndBread();
      final cubit = trip();
      await pumpEventQueue();

      await cubit.pickUp(Id<ShoppingItem>('milk'));
      await cubit.pickUp(Id<ShoppingItem>('bread'));
      await pumpEventQueue();

      expect(screen.requests, <bool>[true, false]);
      await cubit.close();
    });

    test('lets the screen sleep once the basket is emptied again', () async {
      await seedMilkAndBread();
      final cubit = trip();
      await pumpEventQueue();

      await cubit.pickUp(Id<ShoppingItem>('milk'));
      await cubit.reconsider(Id<ShoppingItem>('milk'));
      await pumpEventQueue();

      expect(screen.requests, <bool>[true, false]);
      await cubit.close();
    });

    test('still tells the bloc observer what changed', () async {
      final observer = _RecordingObserver();
      Bloc.observer = observer;
      addTearDown(() => Bloc.observer = const _SilentObserver());
      await seedMilk();
      final cubit = trip();

      await cubit.pickUp(Id<ShoppingItem>('milk'));

      expect(observer.changes, isNotEmpty);
      await cubit.close();
    });

    test('keeps both of two items ticked off at once', () async {
      await seedMilkAndBread();
      final cubit = trip();

      await Future.wait([
        cubit.pickUp(Id<ShoppingItem>('milk')),
        cubit.pickUp(Id<ShoppingItem>('bread')),
      ]);

      final list = await lists.findOpen();
      expect(list.single.items.map((item) => item.status), <ItemStatus>[
        ItemStatus.inBasket,
        ItemStatus.inBasket,
      ]);
    });

    test('keeps what was typed while an item was ticked off', () async {
      await seedMilk();
      final cubit = trip();

      await Future.wait([
        cubit.type('eggs', SpokenLocale.englishUs),
        cubit.pickUp(Id<ShoppingItem>('milk')),
      ]);

      final list = await lists.findOpen();
      expect(list.single.items.map((item) => item.status), <ItemStatus>[
        ItemStatus.inBasket,
        ItemStatus.pending,
      ]);
    });

    test('carries on with the next action after one fails', () async {
      await seedMilkAndBread();
      final cubit = trip();
      lists.writeFailure = StateError('database closed');
      final failed = cubit.pickUp(Id<ShoppingItem>('milk'));
      await expectLater(failed, throwsStateError);
      lists.writeFailure = null;

      await cubit.pickUp(Id<ShoppingItem>('bread'));

      final list = await lists.findOpen();
      expect(list.single.items.last.status, ItemStatus.inBasket);
    });

    blocTest<ShoppingTripCubit, TripState>(
      'says when nothing was heard',
      build: trip,
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.heardNothing,
          'heard nothing',
          isTrue,
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'says nothing was heard when only silence was written down',
      build: trip,
      setUp: () => speech.heard = '  ',
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.heardNothing,
          'heard nothing',
          isTrue,
        ),
      ],
    );

    test('keeps listening while an item is ticked off', () async {
      final cubit = trip();
      await cubit.type('milk', SpokenLocale.englishUs);
      speech.talking = Completer<String?>();
      final listening = cubit.listen(SpokenLocale.englishUs);

      await cubit.pickUp(cubit.state.items.single.id);

      expect(cubit.state.isListening, isTrue);
      speech.talking!.complete(null);
      await listening;
      await cubit.close();
    });

    test('turns the microphone off when listening breaks', () async {
      final cubit = trip();
      await cubit.type('milk', SpokenLocale.englishUs);
      speech.talking = Completer<String?>()..completeError(StateError('bug'));

      await expectLater(cubit.listen(SpokenLocale.englishUs), throwsStateError);
      await cubit.pickUp(cubit.state.items.single.id);

      expect(cubit.state.isListening, isFalse);
      await cubit.close();
    });

    blocTest<ShoppingTripCubit, TripState>(
      'stops listening when the microphone fails',
      build: trip,
      setUp: () => speech.failure = Exception('already listening'),
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.isListening,
          'listening',
          isFalse,
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'says why the microphone could not listen, not that nothing was heard',
      build: trip,
      setUp: () => speech.failure = const MicrophoneUnavailable(
        MicrophoneTrouble.denied,
      ),
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>()
            .having(
              (state) => state.microphoneTrouble,
              'trouble',
              MicrophoneTrouble.denied,
            )
            .having((state) => state.heardNothing, 'heard nothing', isFalse)
            .having((state) => state.isListening, 'listening', isFalse),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'says the microphone failed when it fails without saying why',
      build: trip,
      setUp: () => speech.failure = Exception('already listening'),
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>()
            .having(
              (state) => state.microphoneTrouble,
              'trouble',
              MicrophoneTrouble.failed,
            )
            .having((state) => state.heardNothing, 'heard nothing', isFalse),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'stops listening when what was heard cannot be listed',
      build: trip,
      setUp: () {
        speech.heard = 'milk';
        lists.writeFailure = StateError('database closed');
      },
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.isListening,
          'listening',
          isFalse,
        ),
      ],
      errors: () => <Matcher>[isA<StateError>()],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'stops the microphone when the shopper is done talking',
      build: trip,
      act: (cubit) => cubit.stopListening(),
      verify: (_) => expect(speech.stopped, isTrue),
    );

    blocTest<ShoppingTripCubit, TripState>(
      'opens an empty list before anything is said',
      build: trip,
      act: (cubit) => cubit.open(),
      expect: () => <Matcher>[
        isA<TripState>()
            .having((trip) => trip.list, 'list', isNotNull)
            .having((trip) => trip.items, 'items', isEmpty),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'keeps the list being shopped when asked to open one',
      build: trip,
      setUp: seedMilk,
      act: (cubit) => cubit.open(),
      verify: (_) async =>
          expect((await lists.findOpen()).single.id, Id<ShoppingList>('l1')),
    );

    test('shows what is left to find on the home screen widget', () async {
      final cubit = trip();

      const list = HomeScreenList(
        title: 'Dec 2026',
        items: <HomeScreenItem>[
          HomeScreenItem(
            id: 'milk',
            text: 'Milk',
            tick: 'Tick off Milk',
            menu: 'More for Milk',
          ),
        ],
        empty: 'Nothing left to find',
        emptyHint: 'Tap the microphone to add something',
      );

      await cubit.showOnHomeScreen(list);

      expect(homeScreen.shown, <HomeScreenList>[list]);
      await cubit.close();
    });

    test('ticks off what was ticked on the home screen widget', () async {
      await seedMilk();
      final cubit = trip();
      homeScreen.ticked.add('milk');

      await cubit.tickWhatWasTickedOnHomeScreen();

      expect(cubit.state.items.single.status, ItemStatus.inBasket);
      expect(homeScreen.ticked, isEmpty);
      await cubit.close();
    });

    test('keeps on the widget what it could not tick off yet', () async {
      await seedMilk();
      final cubit = trip();
      await cubit.load();
      homeScreen.ticked.add('milk');
      lists.writeFailure = StateError('database closed');

      await expectLater(
        cubit.tickWhatWasTickedOnHomeScreen(),
        throwsStateError,
      );

      expect(homeScreen.ticked, <String>['milk']);
      lists.writeFailure = null;
      await cubit.close();
    });

    test('skips what was ticked on the home screen but is gone', () async {
      await seedMilk();
      final cubit = trip();
      homeScreen.ticked.addAll(<String>['bread', 'milk']);

      await cubit.tickWhatWasTickedOnHomeScreen();

      expect(cubit.state.items.single.status, ItemStatus.inBasket);
      await cubit.close();
    });

    test('hands over the item opened from the home screen widget', () {
      final opened = <Id<ShoppingItem>>[];
      trip().openFromHomeScreen(opened.add);

      homeScreen.open('milk');

      expect(opened, <Id<ShoppingItem>>[Id<ShoppingItem>('milk')]);
    });

    test("starts listening from the home screen widget's microphone", () async {
      final cubit = trip();

      await cubit.offerDictation(
        'Add by voice',
        SpokenLocale.germanGermany,
        ready: () async => true,
      );
      homeScreen.onDictate!();
      await pumpEventQueue();

      expect(speech.listenedIn, SpokenLocale.germanGermany);
      await cubit.close();
    });

    test('does not listen from the shortcut until ready', () async {
      final cubit = trip();

      await cubit.offerDictation(
        'Add by voice',
        SpokenLocale.frenchFrance,
        ready: () async => false,
      );
      shortcuts.onDictate!();
      await pumpEventQueue();

      expect(speech.listenedIn, isNull);
      await cubit.close();
    });

    test('puts what another app shares on the list, a line each', () async {
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => true);

      shares.share('- milk\n- eggs');
      await pumpEventQueue();

      expect(cubit.state.items.map((item) => item.label), <ItemLabel>[
        ItemLabel('milk'),
        ItemLabel('eggs'),
      ]);
      await cubit.close();
    });

    test('tells how many lines a share put on the list', () async {
      await seedMilk();
      SharedAddition? added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );

      shares.share('- milk\n- eggs');
      await pumpEventQueue();

      expect(added?.count, 2);
      await cubit.close();
    });

    test('tells of no line a share left untouched', () async {
      await seedMilkAndBread();
      SharedAddition? added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );

      shares.share('eggs');
      await pumpEventQueue();

      expect(added?.count, 1);
      await cubit.close();
    });

    test('tells nothing of a share that put nothing on the list', () async {
      await seedMilk();
      var told = false;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (_) => told = true,
        );

      shares.share('-\n\n☐');
      await pumpEventQueue();

      expect(told, isFalse);
      await cubit.close();
    });

    test('takes back the lines a share put on the list', () async {
      await seedMilkAndBread();
      final before = (await lists.findOpen()).single.items;
      late SharedAddition added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );
      shares.share('- eggs\n- jam');
      await pumpEventQueue();

      await cubit.takeBackShare(added);

      expect((await lists.findOpen()).single.items, before);
      expect(cubit.state.items.map((item) => item.id), <Id<ShoppingItem>>[
        Id<ShoppingItem>('milk'),
        Id<ShoppingItem>('bread'),
      ]);
      await cubit.close();
    });

    test('gives a line a share added to its quantity back', () async {
      await seedMilkAndBread();
      final before = (await lists.findOpen()).single.items;
      late SharedAddition added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );
      shares.share('- eggs\n- 2 bread');
      await pumpEventQueue();

      await cubit.takeBackShare(added);

      expect((await lists.findOpen()).single.items, before);
      await cubit.close();
    });

    test('leaves alone a line a share added to, removed since', () async {
      await seedMilkAndBread();
      late SharedAddition added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );
      shares.share('- 2 bread');
      await pumpEventQueue();
      await cubit.remove(Id<ShoppingItem>('bread'));

      await cubit.takeBackShare(added);

      expect(
        (await lists.findOpen()).single.items.map((item) => item.id),
        <Id<ShoppingItem>>[Id<ShoppingItem>('milk')],
      );
      await cubit.close();
    });

    test(
      'leaves no list behind when taking back a share that opened it',
      () async {
        late SharedAddition added;
        final cubit = trip()
          ..acceptShares(
            SpokenLocale.englishUs,
            ready: () async => true,
            onAdded: (addition) => added = addition,
          );
        shares.share('- eggs\n- jam');
        await pumpEventQueue();

        await cubit.takeBackShare(added);

        expect(await lists.findAll(), isEmpty);
        expect(cubit.state.list, isNull);
        await cubit.close();
      },
    );

    test('keeps a list a share opened once more went on it', () async {
      late SharedAddition added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );
      shares.share('- eggs\n- jam');
      await pumpEventQueue();
      await cubit.type('milk', SpokenLocale.englishUs);

      await cubit.takeBackShare(added);

      expect(
        (await lists.findOpen()).single.items.map((item) => item.label),
        <ItemLabel>[ItemLabel('milk')],
      );
      await cubit.close();
    });

    test('keeps the empty list the shopper opened before a share', () async {
      late SharedAddition added;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (addition) => added = addition,
        );
      await cubit.open();
      shares.share('- eggs');
      await pumpEventQueue();

      await cubit.takeBackShare(added);

      expect((await lists.findOpen()).single.items, isEmpty);
      await cubit.close();
    });

    test('only ever adds what another app shares', () async {
      await seedMilkAndBread();
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => true);

      shares.share('remove the milk\ngot the bread');
      await pumpEventQueue();

      final items = await lists.findOpen();
      expect(
        items.single.items
            .where((item) => item.status == ItemStatus.pending)
            .map((item) => item.id),
        containsAll([Id<ShoppingItem>('milk'), Id<ShoppingItem>('bread')]),
      );
      await cubit.close();
    });

    test('puts at most a hundred things from one share on the list', () async {
      // Distinct words, none read as a number: "item ab", "item ac"...
      String word(int n) => String.fromCharCodes([
        'a'.codeUnitAt(0) + n ~/ 26,
        'a'.codeUnitAt(0) + n % 26,
      ]);
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => true);

      shares.share(
        [for (var n = 0; n < 150; n++) 'item ${word(n)}'].join('\n'),
      );
      await pumpEventQueue();

      expect(cubit.state.items, hasLength(100));
      await cubit.close();
    });

    test('reads no further than the first few thousand characters', () async {
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => true);

      shares.share('${'x' * 5000}\nmilk');
      await pumpEventQueue();

      expect(
        cubit.state.items.map((item) => item.label),
        isNot(contains(ItemLabel('milk'))),
      );
      await cubit.close();
    });

    test('reads what is shared in the language last given', () async {
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => true)
        ..acceptShares(SpokenLocale.frenchFrance, ready: () async => true);

      shares.share('- deux pommes');
      await pumpEventQueue();

      expect(cubit.state.items.single.label, ItemLabel('pommes'));
      await cubit.close();
    });

    test('puts nothing on the list for a share of blank lines', () async {
      var told = false;
      final cubit = trip()
        ..acceptShares(
          SpokenLocale.englishUs,
          ready: () async => true,
          onAdded: (_) => told = true,
        );

      shares.share('-\n\n☐');
      await pumpEventQueue();

      expect(await lists.findOpen(), isEmpty);
      expect(told, isFalse);
      await cubit.close();
    });

    test('leaves out what is shared until it is ready for it', () async {
      final cubit = trip()
        ..acceptShares(SpokenLocale.englishUs, ready: () async => false);

      shares.share('milk');
      await pumpEventQueue();

      expect(await lists.findOpen(), isEmpty);
      await cubit.close();
    });

    test('offers the launcher a shortcut that starts listening', () async {
      final cubit = trip();

      await cubit.offerDictation(
        'Add by voice',
        SpokenLocale.frenchFrance,
        ready: () async => true,
      );
      shortcuts.onDictate!();
      await pumpEventQueue();

      expect(shortcuts.title, 'Add by voice');
      expect(speech.listenedIn, SpokenLocale.frenchFrance);
      await cubit.close();
    });

    test('adds nothing when asked what is left before it can say', () async {
      final cubit = trip();
      speech.heard = "What's left?";

      await cubit.listen(SpokenLocale.englishUk);

      expect(speaker.said, isEmpty);
      expect(await lists.findOpen(), isEmpty);
      await cubit.close();
    });

    test('reads aloud what is left when the shopper asks', () async {
      await seedMilkAndBread();
      final cubit = trip()
        ..whatIsLeft = (left) =>
            'Left: ${left.map((item) => item.label.value).join(', ')}';
      await cubit.load();
      await cubit.pickUp(Id<ShoppingItem>('bread'));
      speech.heard = "What's left?";

      await cubit.listen(SpokenLocale.englishUk);

      expect(speaker.said, [('Left: milk', SpokenLocale.englishUk)]);
      expect(cubit.state.items, hasLength(2));
      await cubit.close();
    });

    test('lists a typed question about what is left as it was typed', () async {
      final cubit = trip()..whatIsLeft = (left) => 'Left';

      await cubit.type("What's left?", SpokenLocale.englishUk);

      expect(speaker.said, isEmpty);
      expect(cubit.state.items, hasLength(1));
      await cubit.close();
    });

    test('hands what the shopper shares to the share sheet', () async {
      await trip().share('Dec 2026\n- Milk');

      expect(sharing.shared, <String>['Dec 2026\n- Milk']);
    });

    blocTest<ShoppingTripCubit, TripState>(
      'takes off the list what the shopper says to remove',
      build: trip,
      setUp: () async {
        await seedMilk();
        speech.heard = 'remove the milk';
      },
      act: (cubit) => cubit.listen(SpokenLocale.englishUs),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>().having((state) => state.items, 'items', isEmpty),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'puts an item in the basket',
      build: trip,
      setUp: seedMilk,
      act: (cubit) => cubit.pickUp(Id<ShoppingItem>('milk')),
      expect: () => <Matcher>[milkIs(ItemStatus.inBasket)],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'flags an item the shop does not have today',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        await cubit.markNotStocked(Id<ShoppingItem>('milk'));
      },
      expect: () => <Matcher>[milkIs(ItemStatus.unavailable)],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'puts back an item removed by mistake',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        final removal = await cubit.remove(Id<ShoppingItem>('milk'));
        await cubit.putBack(removal);
      },
      skip: 1,
      expect: () => <Matcher>[milkIs(ItemStatus.pending)],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'puts a ticked item back among those to find',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        await cubit.pickUp(Id<ShoppingItem>('milk'));
        await cubit.reconsider(Id<ShoppingItem>('milk'));
      },
      expect: () => <Matcher>[
        milkIs(ItemStatus.inBasket),
        milkIs(ItemStatus.pending),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'keeps a note on an item',
      build: trip,
      setUp: seedMilk,
      act: (cubit) => cubit.note(Id<ShoppingItem>('milk'), 'lactose-free'),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.single.note,
          'note',
          'lactose-free',
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'takes a mistaken item off the list',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        await cubit.remove(Id<ShoppingItem>('milk'));
      },
      expect: () => <Matcher>[
        isA<TripState>().having((state) => state.items, 'items', isEmpty),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'reopens the finished trip when finishing is undone',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        await cubit.markNotStocked(Id<ShoppingItem>('milk'));
        await cubit.reopen(await cubit.finish());
      },
      skip: 2,
      expect: () => <Matcher>[
        isA<TripState>()
            .having((state) => state.list?.id, 'list', Id<ShoppingList>('l1'))
            .having(
              (state) => state.items.single.status,
              'milk',
              ItemStatus.unavailable,
            ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'finishes the trip and carries what the shop lacked to a new list',
      build: trip,
      setUp: seedMilk,
      act: (cubit) async {
        await cubit.markNotStocked(Id<ShoppingItem>('milk'));
        await cubit.finish();
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>()
            .having(
              (state) => state.list?.id,
              'list',
              isNot(Id<ShoppingList>('l1')),
            )
            .having(
              (state) => state.items.single.status,
              'milk',
              ItemStatus.pending,
            ),
      ],
    );

    test(
      'keeps what was added after finishing when finishing is undone',
      () async {
        await seedMilk();
        final cubit = trip();
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.pickUp(Id<ShoppingItem>('milk'));
        final finished = await cubit.finish();
        await cubit.type('bread', SpokenLocale.englishUs);

        await cubit.reopen(finished);

        expect(await lists.findOpen(), hasLength(1));
        expect(cubit.state.items.map((item) => item.label.value), [
          'milk',
          'bread',
        ]);
      },
    );

    test('finishes the trip once when finish is tapped twice', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.markNotStocked(Id<ShoppingItem>('milk'));

      final (first, second) = await (cubit.finish(), cubit.finish()).wait;

      expect(second, same(first));
      expect((await cubit.pastLists()).map((list) => list.id), [
        Id<ShoppingList>('l1'),
      ]);
      expect(cubit.state.items.single.status, ItemStatus.pending);
    });

    test('finishes the trip again once finishing is undone', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.reopen(await cubit.finish());

      await cubit.finish();

      expect(await lists.findOpen(), isEmpty);
    });

    test('looks back on the finished trips', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.finish();

      expect((await cubit.pastLists()).single.id, Id<ShoppingList>('l1'));
    });

    test('shops a past list again', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.finish();

      await cubit.shopAgain(
        (await cubit.pastLists()).single,
        SpokenLocale.englishUs,
      );

      expect(cubit.state.items.single.label, ItemLabel('milk'));
    });

    test('shops a past list again once when tapped twice', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.finish();
      final past = (await cubit.pastLists()).single;

      await (
        cubit.shopAgain(past, SpokenLocale.englishUs),
        cubit.shopAgain(past, SpokenLocale.englishUs),
      ).wait;

      expect(cubit.state.items.single.quantity, Quantity.single);
    });

    test('shops a past list again after the last time is done', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.finish();
      final past = (await cubit.pastLists()).single;

      await cubit.shopAgain(past, SpokenLocale.englishUs);
      await cubit.shopAgain(past, SpokenLocale.englishUs);

      expect(cubit.state.items.single.quantity.amount, 2);
    });

    test('puts a suggestion on the list once when tapped twice', () async {
      await seedMilk();
      final cubit = trip();
      addTearDown(cubit.close);
      await cubit.finish();
      expect(cubit.state.suggestions, [ItemLabel('milk')]);

      await (
        cubit.addSuggestion(ItemLabel('milk'), SpokenLocale.englishUs),
        cubit.addSuggestion(ItemLabel('milk'), SpokenLocale.englishUs),
      ).wait;

      expect(cubit.state.items.single.label, ItemLabel('milk'));
      expect(cubit.state.items.single.quantity, Quantity.single);
    });

    blocTest<ShoppingTripCubit, TripState>(
      'walks the list again once what waited for an aisle is filed',
      build: trip,
      setUp: seedMilk,
      act: (cubit) => cubit.fileUnfiled(SpokenLocale.englishUs),
      expect: () => <Matcher>[milkIs(ItemStatus.pending)],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'files an item under an aisle of the shop',
      build: trip,
      setUp: seedMilk,
      act: (cubit) =>
          cubit.fileUnder(Id<ShoppingItem>('milk'), Id<StoreSection>('dairy')),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.items.single.sectionId,
          'section',
          Id<StoreSection>('dairy'),
        ),
      ],
    );
  });
}

/// A bloc observer that keeps every change it is told about.
class _RecordingObserver extends BlocObserver {
  final List<Change<Object?>> changes = <Change<Object?>>[];

  @override
  void onChange(BlocBase<Object?> bloc, Change<Object?> change) {
    super.onChange(bloc, change);
    changes.add(change);
  }
}

/// The observer blocs have when nobody watches them.
class _SilentObserver extends BlocObserver {
  const new();
}
