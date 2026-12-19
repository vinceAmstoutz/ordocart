import 'package:domain/domain.dart';
import 'package:intl/intl.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Spells what to buy, and how much, in the shopper's language.
extension ItemTitle on AppLocalizations {
  /// The international symbols of the metric units.
  static const Map<MeasurementUnit, String> _symbols = {
    MeasurementUnit.gram: 'g',
    MeasurementUnit.kilogram: 'kg',
    MeasurementUnit.millilitre: 'mL',
    MeasurementUnit.litre: 'L',
  };

  /// How [label] reads on screen, whatever the amount.
  String labelTitle(ItemLabel label) => _capitalised(label.value);

  /// How [item] reads on screen.
  String itemTitle(ShoppingItem item) =>
      _title(item, NumberFormat.decimalPattern(localeName));

  String _title(ShoppingItem item, NumberFormat amounts) {
    final label = _capitalised(item.label.value);
    final quantity = item.quantity;
    if (quantity == Quantity.single) return label;
    final counted = switch (quantity.unit) {
      MeasurementUnit.pack => itemInPacks,
      MeasurementUnit.bottle => itemInBottles,
      MeasurementUnit.can => itemInCans,
      MeasurementUnit.jar => itemInJars,
      MeasurementUnit.bag => itemInBags,
      _ => null,
    };
    if (counted != null) return counted(quantity.amount, label);
    final amount = amounts.format(quantity.amount);
    final symbol = _symbols[quantity.unit];
    return symbol == null ? '$amount $label' : '$amount $symbol $label';
  }

  /// How [item] reads in the field that corrects it: its title, in words
  /// the parser reads back, so saving it unchanged keeps it as it was.
  /// Its amount is not grouped: the parser would take "1,250" for 1.25.
  String itemText(ShoppingItem item) => _title(
    item,
    NumberFormat.decimalPattern(localeName)..turnOffGrouping(),
  ).replaceFirst(_separator, ' ');

  /// What sets a counted amount apart from its label in a title: "2 bottles
  /// · Wine".
  static const String _separator = ' · ';

  /// [label] as a list writes it: with a capital letter, "Lait", whatever
  /// the microphone or the keyboard gave.
  static String _capitalised(String label) =>
      label[0].toUpperCase() + label.substring(1);
}
