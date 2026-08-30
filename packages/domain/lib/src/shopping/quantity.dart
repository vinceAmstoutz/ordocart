import 'package:meta/meta.dart';

/// How an amount is measured.
enum MeasurementUnit {
  /// Countable things: three apples.
  piece,

  /// Grams.
  gram,

  /// Kilograms.
  kilogram,

  /// Millilitres.
  millilitre,

  /// Litres.
  litre,

  /// A packaged unit: two packs of pasta.
  pack,
}

/// Raised when an amount is zero or below.
class NonPositiveQuantity implements Exception {
  /// Creates the failure for [amount].
  const NonPositiveQuantity(this.amount);

  /// The rejected amount.
  final double amount;
}

/// How much of something to buy.
@immutable
class Quantity {
  /// Creates a quantity of [amount] measured in [unit].
  factory Quantity(double amount, MeasurementUnit unit) {
    if (amount <= 0) {
      throw NonPositiveQuantity(amount);
    }
    return Quantity._(amount, unit);
  }

  const Quantity._(this.amount, this.unit);

  /// One of something, the assumption when nothing was said.
  static const Quantity single = Quantity._(1, MeasurementUnit.piece);

  /// The measured amount.
  final double amount;

  /// The unit [amount] is expressed in.
  final MeasurementUnit unit;

  /// Returns this quantity increased by [other].
  Quantity plus(Quantity other) =>
      Quantity._(amount + other.amount, unit);
}
