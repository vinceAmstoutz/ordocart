import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/section_title.dart';
import 'package:ordocart/trip/item_tile.dart';

/// One stop of the walk: an aisle, named once, above what to take from it.
class AisleCard extends StatelessWidget {
  /// Shows [items], found in [aisle], or in no known aisle when null.
  const new({required this.aisle, required this.items, super.key});

  /// Where the items are found, when the shop map says.
  final StoreSection? aisle;

  /// What to take from it, in walking order.
  final List<ShoppingItem> items;

  @override
  Widget build(BuildContext context) => switch (aisle) {
    // Items in no known aisle are not a place to drop anything.
    null => _card(context, hovered: false),
    final StoreSection known => DragTarget<ShoppingItem>(
      onAcceptWithDetails: (dropped) => context
          .read<ShoppingTripCubit>()
          .fileUnder(dropped.data.id, known.id),
      builder: (context, hovering, _) =>
          _card(context, hovered: hovering.isNotEmpty),
    ),
  };

  /// The card; the aisle an item would land in if dropped now stands out.
  Widget _card(BuildContext context, {required bool hovered}) {
    final content = Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (aisle case final StoreSection known) _Heading(known),
          for (final item in items) ItemTile(item),
        ],
      ),
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: hovered ? colors.secondaryContainer : null,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      // Always under a theme, so the items keep their place in the tree,
      // and a drag started from this card, as it highlights.
      child: Theme(data: hovered ? _onHighlight(theme) : theme, child: content),
    );
  }

  /// [theme] for what is drawn on the highlighted card: in the colour made
  /// to be read on it, light or dark phone alike.
  static ThemeData _onHighlight(ThemeData theme) {
    final on = theme.colorScheme.onSecondaryContainer;
    return theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        onSurface: on,
        onSurfaceVariant: on,
      ),
      textTheme: theme.textTheme.apply(bodyColor: on, displayColor: on),
      listTileTheme: theme.listTileTheme.copyWith(textColor: on, iconColor: on),
    );
  }
}

class _Heading extends StatelessWidget {
  const new(this.aisle);

  final StoreSection aisle;

  /// A hue per usual aisle, so each stop is recognised at a glance.
  static const Map<SeededSection, double> _hues = {
    SeededSection.produce: 120,
    SeededSection.bakery: 32,
    SeededSection.butcher: 4,
    SeededSection.fishmonger: 195,
    SeededSection.dairy: 212,
    SeededSection.frozen: 185,
    SeededSection.dryGoods: 45,
    SeededSection.drinks: 250,
    SeededSection.household: 268,
    SeededSection.hygiene: 320,
    SeededSection.pets: 20,
  };

  static const Map<SeededSection, IconData> _icons = {
    SeededSection.produce: Icons.eco_outlined,
    SeededSection.bakery: Icons.bakery_dining_outlined,
    SeededSection.butcher: Icons.kebab_dining_outlined,
    SeededSection.fishmonger: Icons.set_meal_outlined,
    SeededSection.dairy: Icons.egg_outlined,
    SeededSection.frozen: Icons.ac_unit,
    SeededSection.dryGoods: Icons.rice_bowl_outlined,
    SeededSection.drinks: Icons.local_drink_outlined,
    SeededSection.household: Icons.cleaning_services_outlined,
    SeededSection.hygiene: Icons.soap_outlined,
    SeededSection.pets: Icons.pets,
  };

  /// The hue of an aisle the shopper named: the brand green.
  static const double _ownHue = 145;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final seed = aisle.seededFrom;
    final hue = _hues[seed] ?? _ownHue;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: HSLColor.fromAHSL(1, hue, .45, dark ? .24 : .9).toColor(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _icons[seed] ?? Icons.storefront_outlined,
              size: 20,
              color: HSLColor.fromAHSL(1, hue, .5, dark ? .78 : .3).toColor(),
            ),
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context).sectionTitle(aisle),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
