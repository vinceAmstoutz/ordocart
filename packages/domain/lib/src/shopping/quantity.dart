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

/// How much of something to buy.
@immutable
class Quantity {
  const Quantity._(this.amount, this.unit);

  /// One of something, the assumption when nothing was said.
  static const Quantity single = Quantity._(1, MeasurementUnit.piece);

  /// The measured amount.
  final double amount;

  /// The unit [amount] is expressed in.
  final MeasurementUnit unit;
}
