import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/state/serial_queue.dart';
import 'package:application/src/state/shop_state.dart';
import 'package:application/src/usecases/add_section.dart';
import 'package:application/src/usecases/choose_shop.dart';
import 'package:application/src/usecases/create_shop.dart';
import 'package:application/src/usecases/delete_shop.dart';
import 'package:application/src/usecases/duplicate_shop.dart';
import 'package:application/src/usecases/move_section.dart';
import 'package:application/src/usecases/put_aisle_back.dart';
import 'package:application/src/usecases/rename_shop.dart';
import 'package:application/src/usecases/take_aisle_off.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The map of the shops: which aisles they have and in what order they are
/// walked.
final class ShopCubit extends Cubit<ShopState> {
  /// Creates the cubit over the stored layouts and lists.
  new({
    required StoreLayoutRepository layouts,
    required ShoppingListRepository lists,
    required IdFactory ids,
  }) : _layouts = layouts,
       _createShop = CreateShop(layouts: layouts, ids: ids),
       _moveSection = MoveSection(layouts: layouts),
       _chooseShop = ChooseShop(layouts: layouts),
       _addSection = AddSection(layouts: layouts, ids: ids),
       _takeAisleOff = TakeAisleOff(layouts: layouts, lists: lists),
       _putAisleBack = PutAisleBack(layouts: layouts, lists: lists),
       _renameShop = RenameShop(layouts: layouts),
       _duplicateShop = DuplicateShop(layouts: layouts, ids: ids),
       _deleteShop = DeleteShop(layouts: layouts, lists: lists),
       super(const ShopState());

  final SerialQueue _serial = SerialQueue();
  final StoreLayoutRepository _layouts;
  final CreateShop _createShop;
  final MoveSection _moveSection;
  final ChooseShop _chooseShop;
  final AddSection _addSection;
  final TakeAisleOff _takeAisleOff;
  final PutAisleBack _putAisleBack;
  final RenameShop _renameShop;
  final DuplicateShop _duplicateShop;
  final DeleteShop _deleteShop;

  /// Reads the shops.
  Future<void> load() async {
    emit(
      ShopState(
        shops: await _layouts.findAll(),
        active: await _layouts.findActive(),
      ),
    );
  }

  /// Maps a new shop called [name], seeded with the usual aisles, and shows
  /// it: the aisles the shopper sets up next are the new shop's.
  Future<void> create(SectionName name) => _serial.run(() async {
    final shop = await _createShop(name);
    await _chooseShop(shop.id);
    await load();
  });

  /// Moves [sectionId] of the shop being walked to position [to].
  Future<void> move(Id<StoreSection> sectionId, {required int to}) =>
      _serial.run(() async {
        await _moveSection(state.active!.id, sectionId, to: to);
        await load();
      });

  /// Adds an aisle called [name] to the shop being walked, walked last.
  Future<void> addAisle(SectionName name) => _serial.run(() async {
    // The shop may have been deleted while this waited its turn.
    final active = state.active;
    if (active == null) return;
    await _addSection(active.id, name);
    await load();
  });

  /// Puts the usual aisle [seed] back into the shop being walked, walked
  /// last, unless it is back already, as after a second tap.
  Future<void> restoreAisle(SeededSection seed) => _serial.run(() async {
    final sections = state.active!.sections;
    if (sections.any((section) => section.seededFrom == seed)) return;
    await _addSection(
      state.active!.id,
      SectionName(seed.name),
      seededFrom: seed,
    );
    await load();
  });

  /// Takes [sectionId] off the shop being walked. Returns what was taken
  /// off, for [putAisleBack] to undo it.
  Future<AisleRemoval> removeAisle(Id<StoreSection> sectionId) =>
      _serial.run(() async {
        final removal = await _takeAisleOff(state.active!.id, sectionId);
        await load();
        return removal;
      });

  /// Undoes [removal]: the aisle is back where it was, with what was found
  /// and filed there.
  Future<void> putAisleBack(AisleRemoval removal) => _serial.run(() async {
    await _putAisleBack(removal);
    await load();
  });

  /// Calls the shop being walked [name] from now on.
  Future<void> rename(SectionName name) => _serial.run(() async {
    await _renameShop(state.active!.id, name);
    await load();
  });

  /// Walks a copy of the shop being walked, called [name].
  Future<void> duplicate(SectionName name) => _serial.run(() async {
    await _duplicateShop(state.active!.id, name);
    await load();
  });

  /// Forgets the shop being walked.
  Future<void> delete() => _serial.run(() async {
    await _deleteShop(state.active!.id);
    await load();
  });

  /// Walks the shop [layoutId] from now on.
  Future<void> choose(Id<StoreLayout> layoutId) => _serial.run(() async {
    await _chooseShop(layoutId);
    await load();
  });
}
