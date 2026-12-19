import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/trip/shop_choice.dart';

/// Offers the launcher an "Add by voice" shortcut, titled in the app's
/// language: a long press on the icon, or the shortcut dragged onto the home
/// screen, starts listening straight away.
class DictationShortcut extends StatefulWidget {
  /// Offers the shortcut while [child] is shown.
  const new({required this.child, super.key});

  /// What is shown.
  final Widget child;

  @override
  State<DictationShortcut> createState() => _DictationShortcutState();
}

class _DictationShortcutState extends State<DictationShortcut> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Offered again whenever the language changes, to retitle it.
    unawaited(
      context.read<ShoppingTripCubit>().offerDictation(
        AppLocalizations.of(context).speak,
        context.spokenLocale,
        ready: () => shopChosenFor(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
