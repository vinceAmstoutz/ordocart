import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/text_prompt.dart';

/// Asks what something new (a shop, an aisle) is called.
abstract final class NamePrompt {
  /// Asks under [title] for a name typed in a field labelled [fieldLabel],
  /// confirmed by [confirmLabel] and starting from [initial]; null when
  /// cancelled.
  static Future<SectionName?> ask(
    BuildContext context, {
    required String title,
    required String fieldLabel,
    required String confirmLabel,
    SectionName? initial,
  }) => TextPrompt.ask(
    context,
    title: title,
    fieldLabel: fieldLabel,
    confirmLabel: confirmLabel,
    initialText: initial?.value ?? '',
    read: _named,
  );

  static SectionName? _named(String text) {
    try {
      return SectionName(text);
    } on BlankSectionName {
      return null;
    }
  }
}
