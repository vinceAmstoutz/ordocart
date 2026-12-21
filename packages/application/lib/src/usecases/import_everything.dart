import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/ports/transaction.dart';
import 'package:domain/domain.dart';

/// How many lists and shops a file added.
typedef Imported = ({int lists, int shops});

/// Adds the lists and shops of a file, and where the shops keep things, to
/// those on the phone.
class ImportEverything {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._memory,
    required this._file,
    required this._transaction,
    required this._ids,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;
  final SnapshotFile _file;
  final Transaction _transaction;
  final IdFactory _ids;

  /// Reads the file the shopper picks and adds what it holds; returns how
  /// much was added, or null when they picked no file.
  Future<Imported?> call() async {
    final snapshot = await _file.open();
    if (snapshot == null) return null;
    // All or nothing: a file half added is one the shopper cannot add again.
    return await _transaction.run(() => _add(snapshot));
  }

  Future<Imported> _add(Snapshot snapshot) async {
    // What is on the phone already stays as the shopper left it: a file
    // made earlier must not undo what they did since.
    final knownShops = {for (final shop in await _layouts.findAll()) shop.id};
    final newShops = [
      for (final shop in snapshot.shops)
        if (!knownShops.contains(shop.id)) shop,
    ];
    final known = await _lists.findAll();
    final knownLists = {for (final list in known) list.id};
    // A shop is shopped one list at a time: a list from the file for a shop
    // that already has one comes in as finished.
    final shopping = {
      for (final list in known)
        if (list.status == ListStatus.open) list.shopId,
    };
    final taken = {
      for (final list in known)
        for (final item in list.items) item.id,
    };
    final newLists = [
      for (final list in snapshot.lists)
        if (!knownLists.contains(list.id))
          if (list.status == ListStatus.open && !shopping.add(list.shopId))
            _withFreeIds(list.close().list, taken)
          else
            _withFreeIds(list, taken),
    ];
    for (final shop in newShops) {
      await _layouts.save(shop);
    }
    // The file has them newest first, and the newest stored comes first:
    // stored oldest first, they keep their order.
    await _lists.saveAll(newLists.reversed.toList(growable: false));
    for (final aisle in snapshot.aisles) {
      // Where the phone already files a thing is what the shopper did since.
      if (await _memory.recall(aisle.label, aisle.layoutId) == null) {
        await _memory.remember(aisle.label, aisle.sectionId, aisle.layoutId);
      }
    }
    await _walkAShop();
    return (lists: newLists.length, shops: newShops.length);
  }

  /// [list] with a fresh identity for each item whose identity is [taken],
  /// and its own added to them.
  ///
  /// An item moved to another shop's list keeps its identity: a file made
  /// after the move has it on a list the phone has not had yet.
  ShoppingList _withFreeIds(ShoppingList list, Set<Id<ShoppingItem>> taken) =>
      ShoppingList.restored(
        id: list.id,
        name: list.name,
        status: list.status,
        shopId: list.shopId,
        items: [
          for (final item in list.items)
            if (taken.add(item.id))
              item
            else
              ShoppingItem.restored(
                id: _ids.create<ShoppingItem>(),
                label: item.label,
                quantity: item.quantity,
                status: item.status,
                sectionId: item.sectionId,
                note: item.note,
              ),
        ],
      );

  /// Walks a shop when none is, as on a phone the file is the first thing
  /// added to: with no shop walked, nothing imported would be in view.
  Future<void> _walkAShop() async {
    if (await _layouts.findActive() != null) return;
    final shops = await _layouts.findAll();
    if (shops.isNotEmpty) await _layouts.activate(shops.first.id);
  }
}
