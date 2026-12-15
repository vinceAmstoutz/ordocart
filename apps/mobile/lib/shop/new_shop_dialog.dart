import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Asks what a new shop is called.
class NewShopDialog extends StatefulWidget {
  /// Creates the dialog.
  const new({super.key});

  @override
  State<NewShopDialog> createState() => _NewShopDialogState();
}

class _NewShopDialogState extends State<NewShopDialog> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(strings.newShop),
      content: TextField(
        controller: _name,
        autofocus: true,
        decoration: InputDecoration(labelText: strings.shopName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) {
            final name = _parsedName();
            return FilledButton(
              onPressed: name == null
                  ? null
                  : () => Navigator.of(context).pop(name),
              child: Text(strings.create),
            );
          },
        ),
      ],
    );
  }

  /// The name typed so far, or null while it is blank.
  SectionName? _parsedName() {
    try {
      return SectionName(_name.text);
    } on BlankSectionName {
      return null;
    }
  }
}
