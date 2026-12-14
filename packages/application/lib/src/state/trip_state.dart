import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What the shopper sees of the trip in progress.
@immutable
final class TripState {
  /// Creates a state.
  const new({
    this.list,
    this.items = const <ShoppingItem>[],
    this.isLoading = false,
  });

  /// Nothing known yet: the stored list is still being read.
  const new loading() : this(isLoading: true);

  /// The list being shopped, or null when none is open.
  final ShoppingList? list;

  /// What is on it, in the order the shop is walked.
  final List<ShoppingItem> items;

  /// Whether the stored list is still being read.
  final bool isLoading;
}
