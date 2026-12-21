import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/trip/item_title.dart';

/// Words, in the app's language, the answer to "what's left?" asked into
/// the microphone, and shows it, while [child] is shown.
class WhatIsLeft extends StatefulWidget {
  /// Words the answer while [child] is shown.
  const new({required this.child, super.key});

  /// What is shown.
  final Widget child;

  @override
  State<WhatIsLeft> createState() => _WhatIsLeftState();
}

class _WhatIsLeftState extends State<WhatIsLeft> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Worded again whenever the language changes.
    final strings = AppLocalizations.of(context);
    context.read<ShoppingTripCubit>().whatIsLeft = (left) {
      final answer = left.isEmpty
          ? strings.nothingLeftToFind
          : strings.stillToFind(left.map(strings.itemTitle).join(', '));
      // Shown as well as said: the phone may have no voice, or be muted.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(answer)));
      return answer;
    };
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
