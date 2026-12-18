import 'package:application/src/ports/gesture_settings.dart';
import 'package:bloc/bloc.dart';

/// The side a swipe deletes an item on; left until the stored choice is read.
final class GestureCubit extends Cubit<SwipeSide> {
  /// Creates the cubit over the stored choice.
  new({required this._settings}) : super(SwipeSide.left);

  final GestureSettings _settings;

  /// Reads the shopper's choice.
  Future<void> load() async => emit(await _settings.deleteSide());

  /// Deletes on [side] from now on, and remembers it.
  Future<void> deleteOn(SwipeSide side) async {
    await _settings.deleteOn(side);
    emit(side);
  }
}
