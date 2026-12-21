import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/ports/transaction.dart';
import 'package:domain/domain.dart';

/// How many lists and shops a file added.
typedef Imported = ({int lists, int shops});

/// Adds the lists and shops of a file to those on the phone.
class ImportEverything {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._file,
    required this._transaction,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SnapshotFile _file;
  final Transaction _transaction;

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
    final newLists = [
      for (final list in snapshot.lists)
        if (!knownLists.contains(list.id))
          if (list.status == ListStatus.open && !shopping.add(list.shopId))
            list.close().list
          else
            list,
    ];
    for (final shop in newShops) {
      await _layouts.save(shop);
    }
    await _lists.saveAll(newLists);
    await _walkAShop();
    return (lists: newLists.length, shops: newShops.length);
  }

  /// Walks a shop when none is, as on a phone the file is the first thing
  /// added to: with no shop walked, nothing imported would be in view.
  Future<void> _walkAShop() async {
    if (await _layouts.findActive() != null) return;
    final shops = await _layouts.findAll();
    if (shops.isNotEmpty) await _layouts.activate(shops.first.id);
  }
}
