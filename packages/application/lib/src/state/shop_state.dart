import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// The shops the shopper has mapped, and the one being walked.
@immutable
final class ShopState {
  /// Creates a state.
  const new({this.shops = const <StoreLayout>[], this.active});

  /// Every shop mapped so far.
  final List<StoreLayout> shops;

  /// The shop being walked, or null when none was chosen.
  final StoreLayout? active;
}
