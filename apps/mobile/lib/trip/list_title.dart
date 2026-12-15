import 'package:domain/domain.dart';
import 'package:intl/intl.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Spells list names in the shopper's language.
extension ListTitle on AppLocalizations {
  /// How [name] reads on screen.
  String listTitle(ListName name) => switch (name) {
    PeriodListName(:final month, :final year) => listName(
      DateFormat.MMMM(localeName).format(DateTime(year, month)),
      '$year',
    ),
    CustomListName(:final value) => value,
  };
}
