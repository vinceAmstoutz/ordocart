import 'dart:async';

import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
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

    blocTest<TransferCubit, TransferState>(
      'says the lists were saved',
      build: transfer,
      act: (cubit) => cubit.export(),
      expect: () => [isA<TransferWorking>(), isA<TransferExported>()],
    );

    blocTest<TransferCubit, TransferState>(
      'says nothing when the shopper backs out of saving',
      build: transfer,
      setUp: () => file.backsOut = true,
      act: (cubit) => cubit.export(),
      expect: () => [isA<TransferWorking>(), isA<TransferIdle>()],
    );

    blocTest<TransferCubit, TransferState>(
      'says the lists could not be saved',
      build: transfer,
      setUp: () => file.failure = const FileSystemFull(),
      act: (cubit) => cubit.export(),
      expect: () => [
        isA<TransferWorking>(),
        isA<TransferFailed>().having(
          (state) => state.reason,
          'reason',
          TransferFailure.notSaved,
        ),
      ],
    );

    test('asks for one file when saving is tapped twice', () async {
      final cubit = transfer();
      addTearDown(cubit.close);
      file.dialog = Completer<void>();

      final first = cubit.export();
      final second = cubit.export();
      file.dialog!.complete();
      await (first, second).wait;

      expect(file.asked, 1);
      expect(cubit.state, isA<TransferExported>());
    });

    test('adds one file when importing is tapped twice', () async {
      final cubit = transfer();
      addTearDown(cubit.close);
      file.dialog = Completer<void>();

      final first = cubit.import();
      final second = cubit.import();
      file.dialog!.complete();
      await (first, second).wait;

      expect(file.asked, 1);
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
    blocTest<TransferCubit, TransferState>(
      'says how many lists and shops a file added',
      build: transfer,
      setUp: () => file.picked = Snapshot(
        lists: [
          ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 12, year: 2026),
          ),
        ],
        shops: const [],
      ),
      act: (cubit) => cubit.import(),
      expect: () => [
        isA<TransferWorking>(),
        isA<TransferImported>().having((state) => state.imported, 'imported', (
          lists: 1,
          shops: 0,
        )),
      ],
    );

    blocTest<TransferCubit, TransferState>(
      'says nothing when the shopper picks no file',
      build: transfer,
      act: (cubit) async => expect(await cubit.import(), isNull),
      expect: () => [isA<TransferWorking>(), isA<TransferIdle>()],
    );

    for (final (kind, failure, reason) in [
      (
        'one the app never saved',
        const FormatException('Not an OrdoCart file'),
        TransferFailure.notAnExport,
      ),
      (
        'one a newer app saved',
        const NewerSnapshot(),
        TransferFailure.newerExport,
      ),
      (
        'one too large to be an export',
        const SnapshotTooLarge(),
        TransferFailure.tooLarge,
      ),
      (
        'one that cannot be read',
        const FileSystemFull(),
        TransferFailure.notAdded,
      ),
    ]) {
      blocTest<TransferCubit, TransferState>(
        'says why a file could not be added: $kind',
        build: transfer,
        setUp: () => file.failure = failure,
        act: (cubit) async => expect(await cubit.import(), isNull),
        expect: () => [
          isA<TransferWorking>(),
          isA<TransferFailed>().having(
            (state) => state.reason,
            'reason',
            reason,
          ),
        ],
      );
    }

    blocTest<TransferCubit, TransferState>(
      'says a file could not be added when the phone cannot store it',
      build: transfer,
      setUp: () {
        file.picked = Snapshot(
          lists: [
            ShoppingList.opened(
              id: Id<ShoppingList>('l1'),
              name: PeriodListName(month: 12, year: 2026),
            ),
          ],
          shops: const [],
        );
        lists.unwritable = Id<ShoppingList>('l1');
      },
      act: (cubit) => cubit.import(),
      expect: () => [
        isA<TransferWorking>(),
        isA<TransferFailed>().having(
          (state) => state.reason,
          'reason',
          TransferFailure.notAdded,
        ),
      ],
    );
  });
}

/// What a phone with no room left throws.
class FileSystemFull implements Exception {
  const new();
}
