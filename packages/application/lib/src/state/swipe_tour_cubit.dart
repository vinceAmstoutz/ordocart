import 'package:application/src/ports/gesture_settings.dart';
import 'package:bloc/bloc.dart';

/// Whether the tour of the swipes is due: once, on the first start.
final class SwipeTourCubit extends Cubit<bool> {
  /// Creates the cubit over the stored record of the tour.
  new({required this._settings}) : super(false);

  final GestureSettings _settings;

  /// Finds out whether the shopper still has to see the tour.
  Future<void> load() async => emit(!await _settings.hasSeenSwipeTour());

  /// Records the tour as seen, so it never shows again.
  Future<void> seen() async {
    await _settings.sawSwipeTour();
    emit(false);
  }
}
