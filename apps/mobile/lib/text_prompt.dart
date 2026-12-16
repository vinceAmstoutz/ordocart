import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Asks the shopper to type something, and reads it as a [T].
class TextPrompt<T extends Object> extends StatefulWidget {
  /// Asks under [title] for text typed in a field labelled [fieldLabel],
  /// read by [read] and confirmed by [confirmLabel].
  const new({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.read,
    super.key,
  });

  /// What is being asked for.
  final String title;

  /// The label of the text field.
  final String fieldLabel;

  /// The label of the button that accepts the text.
  final String confirmLabel;

  /// What the text typed so far means, or null while it means nothing.
  final T? Function(String text) read;

  /// Shows the prompt and returns what was typed, or null when cancelled.
  static Future<T?> ask<T extends Object>(
    BuildContext context, {
    required String title,
    required String fieldLabel,
    required String confirmLabel,
    required T? Function(String text) read,
  }) => showDialog<T>(
    context: context,
    builder: (_) => TextPrompt<T>(
      title: title,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
      read: read,
    ),
  );

  @override
  State<TextPrompt<T>> createState() => _TextPromptState<T>();
}

class _TextPromptState<T extends Object> extends State<TextPrompt<T>> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _text,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.fieldLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        ListenableBuilder(
          listenable: _text,
          builder: (context, _) {
            final value = widget.read(_text.text);
            return FilledButton(
              onPressed: value == null
                  ? null
                  : () => Navigator.of(context).pop(value),
              child: Text(widget.confirmLabel),
            );
          },
        ),
      ],
    );
  }
}
