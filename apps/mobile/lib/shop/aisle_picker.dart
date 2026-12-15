import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/section_title.dart';

/// Lets the shopper pick one aisle of [shop], in walking order.
class AislePicker extends StatelessWidget {
  /// Offers the aisles of [shop].
  const new(this.shop, {super.key});

  /// The shop whose aisles are offered.
  final StoreLayout shop;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(strings.fileUnder),
      children: [
        for (final section in shop.sections)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(section),
            child: Text(strings.sectionTitle(section)),
          ),
      ],
    );
  }
}
