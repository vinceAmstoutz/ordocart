import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/state/shop_state.dart';
import 'package:application/src/usecases/create_shop.dart';
import 'package:application/src/usecases/move_section.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The map of the shops: which aisles they have and in what order they are
/// walked.
final class ShopCubit extends Cubit<ShopState> {
  /// Creates the cubit over the stored layouts.
  new({required StoreLayoutRepository layouts, required IdFactory ids})
    : _layouts = layouts,
      _createShop = CreateShop(layouts: layouts, ids: ids),
      _moveSection = MoveSection(layouts: layouts),
      super(const ShopState());

  final StoreLayoutRepository _layouts;
  final CreateShop _createShop;
  final MoveSection _moveSection;

  /// Reads the shops.
  Future<void> load() async {
    emit(
      ShopState(
        shops: await _layouts.findAll(),
        active: await _layouts.findActive(),
      ),
    );
  }

  /// Maps a new shop called [name], seeded with the usual aisles.
  Future<void> create(SectionName name) async {
    await _createShop(name);
    await load();
  }

  /// Moves [sectionId] of the shop being walked to position [to].
  Future<void> move(Id<StoreSection> sectionId, {required int to}) async {
    await _moveSection(state.active!.id, sectionId, to: to);
    await load();
  }
}
