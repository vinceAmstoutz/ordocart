import 'package:domain/domain.dart';
import 'package:intl/intl.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';

/// Spells what to buy, and how much, in the shopper's language.
extension ItemTitle on AppLocalizations {
  /// How [item] reads on screen.
  String itemTitle(ShoppingItem item) {
    final label = item.label.value;
    if (item.quantity == Quantity.single) return label;
    final amount = NumberFormat.decimalPattern(localeName)
        .format(item.quantity.amount);
    return '$amount $label';
  }
}
