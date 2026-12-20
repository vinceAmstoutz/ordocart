import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/spoken_locale_of.dart';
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Taken again whenever the language changes, to read it in that one:
    // depending on the app's locale is what calls this again then.
    Localizations.localeOf(context);
    context.read<ShoppingTripCubit>().acceptShares(
      context.spokenLocale,
      ready: () => shopChosenFor(context),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
