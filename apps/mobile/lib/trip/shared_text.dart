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
    // After the first frame: a share may ask the shopper at once, and a
    // question needs the app's words, which are not readable before.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accept(context.read<LanguageCubit>().state);
    });
  }

  /// Takes shares in [language], once it is known: what was shared to open
  /// the app waits for it rather than being read in a language worked out
  /// too early.
  void _accept(AppLanguage? language) {
    if (language == null) return;
    context.read<ShoppingTripCubit>().acceptShares(
      language.locale,
      ready: () async =>
          await _confirmed() && mounted && await shopChosenFor(context),
    );
  }

  /// Whether the shopper wants what was shared on the list: another app
  /// can share anything, at any time.
  Future<bool> _confirmed() async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.addSharedQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.add),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<LanguageCubit, AppLanguage?>(
        // Taken again whenever the language changes, to read it in that one.
        listener: (_, language) => _accept(language),
        child: widget.child,
      );
}
