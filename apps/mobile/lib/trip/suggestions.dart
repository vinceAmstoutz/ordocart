import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/trip/item_title.dart';
import 'package:ordocart/trip/one_at_a_time.dart';

/// What past lists held, one tap from going back on this one.
class Suggestions extends StatelessWidget {
  /// Creates the row.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final suggestions = context.select<ShoppingTripCubit, List<ItemLabel>>(
      (trip) => trip.state.suggestions,
    );
    if (suggestions.isEmpty) return const SizedBox.shrink();
    // Aligned with the list's name above it, and scrolled when it overflows.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        spacing: 8,
        children: [
          for (final label in suggestions)
            // Keyed by what it lists, so its tap guard stays with it.
            OneAtATime(
              key: ValueKey(label),
              action: () => context.read<ShoppingTripCubit>().addSuggestion(
                label,
                context.spokenLocale,
              ),
              builder: (context, onPressed) => ActionChip(
                avatar: const Icon(Icons.add),
                label: Text(strings.labelTitle(label)),
                onPressed: onPressed,
              ),
            ),
        ],
      ),
    );
  }
}
