import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Shown once nothing is left to find: the trip is over, so the next list
/// can start. Not a dialog, so an item ticked by mistake can still be
/// unticked.
class AllInBasket extends StatelessWidget {
  /// Offers to finish the trip and start a new list.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_basket),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strings.nothingLeftToFind,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<ShoppingTripCubit>().finish(),
              child: Text(strings.startNewList),
            ),
          ],
        ),
      ),
    );
  }
}
