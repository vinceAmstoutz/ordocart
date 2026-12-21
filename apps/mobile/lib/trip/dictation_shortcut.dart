import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/trip/shop_choice.dart';

/// Offers the launcher a "Speak" shortcut, titled in the app's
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
    // Offered again whenever the screen language changes, to retitle it.
    _offer();
  }

  /// Offers the shortcut in the language the shopper speaks, once it is
  /// known: a launch from the shortcut waits for it rather than listening
  /// in a language worked out too early.
  void _offer() {
    final language = context.read<LanguageCubit>().state;
    if (language == null) return;
    unawaited(
      context.read<ShoppingTripCubit>().offerDictation(
        AppLocalizations.of(context).speak,
        language.locale,
        ready: () => shopChosenFor(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<LanguageCubit, AppLanguage?>(
        // Offered again whenever the spoken language changes, to listen in it.
        listener: (_, _) => _offer(),
        child: widget.child,
      );
}
