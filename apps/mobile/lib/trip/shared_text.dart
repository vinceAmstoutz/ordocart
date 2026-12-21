import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/trip/shop_choice.dart';

/// Puts on the list what other apps share to this one as text, a list in a
/// note or a message, one thing per line.
class SharedText extends StatefulWidget {
  /// Takes shares while [child] is shown.
  const new({required this.child, super.key});

  /// What is shown.
  final Widget child;

  @override
  State<SharedText> createState() => _SharedTextState();
}

class _SharedTextState extends State<SharedText> {
  @override
  void initState() {
    super.initState();
    // After the first frame: a share may ask the shopper at once which shop
    // it is for, and a question needs the app's words, not readable before.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accept(context.read<LanguageCubit>().state);
    });
  }

  /// Takes shares in [language], once it is known: what was shared to open
  /// the app waits for it rather than being read in a language worked out
  /// too early.
  ///
  /// What was shared goes on the list at once: asking first would stand in
  /// the way of every share made on purpose, so one made by mistake is
  /// undone instead.
  void _accept(AppLanguage? language) {
    if (language == null) return;
    context.read<ShoppingTripCubit>().acceptShares(
      language.locale,
      ready: () async => mounted && await shopChosenFor(context),
      onAdded: _offerToUndo,
    );
  }

  /// Says how many lines what was shared put on the list, offering to take
  /// them back.
  void _offerToUndo(SharedAddition addition) {
    if (!mounted) return;
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.sharedAdded(addition.count)),
          // Goes away on its own, as Android's offers to undo do.
          persist: false,
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () => trip.takeBackShare(addition),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<LanguageCubit, AppLanguage?>(
        // Taken again whenever the language changes, to read it in that one.
        listener: (_, language) => _accept(language),
        child: widget.child,
      );
}
