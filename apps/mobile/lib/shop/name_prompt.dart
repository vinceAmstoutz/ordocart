import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Asks what something new (a shop, an aisle) is called.
class NamePrompt extends StatefulWidget {
  /// Asks under [title] for a name typed in a field labelled [fieldLabel],
  /// confirmed by [confirmLabel].
  const new({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    super.key,
  });

  /// What is being named.
  final String title;

  /// The label of the name field.
  final String fieldLabel;

  /// The label of the button that accepts the name.
  final String confirmLabel;

  /// Shows the prompt and returns the name given, or null when cancelled.
  static Future<SectionName?> ask(
    BuildContext context, {
    required String title,
    required String fieldLabel,
    required String confirmLabel,
  }) => showDialog<SectionName>(
    context: context,
    builder: (_) => NamePrompt(
      title: title,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
    ),
  );

  @override
  State<NamePrompt> createState() => _NamePromptState();
}

class _NamePromptState extends State<NamePrompt> {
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
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.fieldLabel),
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
              child: Text(widget.confirmLabel),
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
