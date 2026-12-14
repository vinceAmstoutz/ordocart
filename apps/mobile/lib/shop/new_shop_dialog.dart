import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';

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
        FilledButton(
          onPressed: () => Navigator.of(context).pop(SectionName(_name.text)),
          child: Text(strings.create),
        ),
      ],
    );
  }
}
