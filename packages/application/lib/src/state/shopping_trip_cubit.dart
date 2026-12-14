import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/state/trip_state.dart';
import 'package:application/src/usecases/walk_the_list.dart';
import 'package:bloc/bloc.dart';

/// The shopping trip as the shopper drives it: talking items onto the list
/// and dealing with each one in the aisle.
final class ShoppingTripCubit extends Cubit<TripState> {
  /// Creates the trip over the stores it reads and writes.
  new({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
  }) : _lists = lists,
       _walk = WalkTheList(lists: lists, layouts: layouts),
       super(const TripState.loading());

  final ShoppingListRepository _lists;
  final WalkTheList _walk;

  /// Reads the list being shopped.
  Future<void> load() async {
    emit(TripState(list: await _lists.findOpen(), items: await _walk()));
  }
}
