import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Runs [change], one the shopper asked for, and tells them when it could
/// not be saved rather than failing in silence.
///
/// What to tell is found in [context] before [change] starts, so a change
/// that first asks the shopper something may still be told about.
Future<void> attempt(
  BuildContext context,
  Future<void> Function() change,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).changeNotSaved;
  try {
    await change();
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}
