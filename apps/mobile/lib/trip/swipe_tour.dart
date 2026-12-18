import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Shows, once, what swiping an item does, on the sides the shopper picked.
class SwipeTour extends StatelessWidget {
  /// Creates the tour.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final deletesLeft = context.watch<GestureCubit>().state == SwipeSide.left;
    final (deleteSwipe, carrySwipe) = deletesLeft
        ? (strings.swipeLeft, strings.swipeRight)
        : (strings.swipeRight, strings.swipeLeft);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.swipeTourTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _Hint(
              icon: Icons.delete_outline,
              text: strings.swipeTourDelete(deleteSwipe),
            ),
            _Hint(icon: Icons.redo, text: strings.swipeTourCarry(carrySwipe)),
            _Hint(icon: Icons.more_vert, text: strings.swipeTourMenu),
            _Hint(icon: Icons.settings, text: strings.swipeTourSettings),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.gotIt),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of the tour: what a gesture or a button does.
class _Hint extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(text),
  );
}
