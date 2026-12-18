/// A side an item can be swiped towards.
enum SwipeSide {
  /// Towards the left edge of the screen.
  left,

  /// Towards the right edge of the screen.
  right,
}

/// Keeps how the shopper likes to swipe items away.
abstract interface class GestureSettings {
  /// The side a swipe deletes an item on; the other side carries it over to
  /// the next list.
  Future<SwipeSide> deleteSide();

  /// Records [side] as the one a swipe deletes on.
  Future<void> deleteOn(SwipeSide side);

  /// Whether the shopper was already shown what the swipes do.
  Future<bool> hasSeenSwipeTour();

  /// Records that the shopper was shown what the swipes do.
  Future<void> sawSwipeTour();
}
