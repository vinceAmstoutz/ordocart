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

  /// A bottle: a bottle of wine.
  bottle,

  /// A can or tin: a can of tuna.
  can,

  /// A jar or pot: a jar of jam.
  jar,

  /// A bag: a bag of grated cheese.
  bag,
}

/// Raised when an amount is zero or below.
class NonPositiveQuantity implements Exception {
  /// Creates the failure for [amount].
  const new(this.amount);

  /// The rejected amount.
  final double amount;
}

/// Raised when an amount is not a finite number: "1e999" bottles cannot be
/// bought, stored or written out.
class UnmeasurableQuantity implements Exception {
  /// Creates the failure for [amount].
  const new(this.amount);

  /// The rejected amount.
  final double amount;
}

/// Raised when two amounts measured differently are combined.
class MismatchedUnits implements Exception {
  /// Creates the failure for [left] and [right].
  const new(this.left, this.right);

  /// The unit of the quantity being added to.
  final MeasurementUnit left;

  /// The unit of the quantity being added.
  final MeasurementUnit right;
}

/// How much of something to buy.
@immutable
class Quantity {
  /// Creates a quantity of [amount] measured in [unit].
  factory(double amount, MeasurementUnit unit) {
    if (!amount.isFinite) {
      throw UnmeasurableQuantity(amount);
    }
    if (amount <= 0) {
      throw NonPositiveQuantity(amount);
    }
    return Quantity._(amount, unit);
  }

  const new _(this.amount, this.unit);

  /// One of something, the assumption when nothing was said.
  static const Quantity single = Quantity._(1, MeasurementUnit.piece);

  /// The measured amount.
  final double amount;

  /// The unit [amount] is expressed in.
  final MeasurementUnit unit;

  /// Returns this quantity increased by [other].
  ///
  /// Throws [UnmeasurableQuantity] when the sum is too large to be a number,
  /// and [MismatchedUnits] when [other] is measured differently. Converting
  /// between units is deliberately not attempted: two litres of milk and three
  /// hundred grams of milk are two different purchases, and guessing which one
  /// was meant would silently corrupt the list.
  Quantity plus(Quantity other) {
    if (other.unit != unit) {
      throw MismatchedUnits(unit, other.unit);
    }
    return Quantity(amount + other.amount, unit);
  }

  @override
  bool operator ==(Object other) =>
      other is Quantity && other.amount == amount && other.unit == unit;

  @override
  int get hashCode => amount.hashCode;
}
