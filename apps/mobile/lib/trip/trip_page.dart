import 'dart:math' as math;

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/layout.dart';
import 'package:ordocart/settings/settings_page.dart';
import 'package:ordocart/shop/shop_page.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/text_prompt.dart';
import 'package:ordocart/trip/add_bar.dart';
import 'package:ordocart/trip/aisle_card.dart';
import 'package:ordocart/trip/all_in_basket.dart';
import 'package:ordocart/trip/basket_progress.dart';
import 'package:ordocart/trip/carried_item.dart';
import 'package:ordocart/trip/finish_trip.dart';
import 'package:ordocart/trip/item_title.dart';
import 'package:ordocart/trip/list_title.dart';
import 'package:ordocart/trip/past_lists_page.dart';
import 'package:ordocart/trip/shop_switcher.dart';
import 'package:ordocart/trip/suggestions.dart';
import 'package:ordocart/trip/swipe_tour.dart';

/// The list being shopped, in the order the shop is walked.
class TripPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return BlocListener<SwipeTourCubit, bool>(
      // On the first start, what the swipes do is shown once.
      listenWhen: (_, due) => due,
      listener: (context, _) async {
        final tour = context.read<SwipeTourCubit>();
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => const SwipeTour(),
        );
        await tour.seen();
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: strings.shops,
              icon: const Icon(Icons.storefront),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const ShopPage())),
            ),
            IconButton(
              tooltip: strings.pastLists,
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PastListsPage()),
              ),
            ),
            IconButton(
              tooltip: strings.settings,
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
              ),
            ),
            // Nothing to share or finish before a list is open.
            BlocBuilder<ShoppingTripCubit, TripState>(
              builder: (context, trip) => IconButton(
                tooltip: strings.shareList,
                icon: const Icon(Icons.share),
                onPressed: switch (trip.list) {
                  final list? => () => context.read<ShoppingTripCubit>().share(
                    _asText(strings, list, trip.items),
                  ),
                  null => null,
                },
              ),
            ),
            // Nothing to finish before a list is open.
            BlocBuilder<ShoppingTripCubit, TripState>(
              builder: (context, trip) => IconButton(
                tooltip: strings.finishTrip,
                icon: const Icon(Icons.done_all),
                onPressed: switch (trip.list) {
                  final list? => () => _finish(context, list),
                  null => null,
                },
              ),
            ),
          ],
          // The list's name gets the whole width, under the actions, so long
          // names and long words still fit.
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(_headerHeight(context)),
            child: BlocBuilder<ShoppingTripCubit, TripState>(
              builder: (context, trip) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, _below),
                child: Row(
                  spacing: 14,
                  // In large text the ring lines up with the list's name, as
                  // it no longer spans the name and the shop.
                  crossAxisAlignment: _ringLift(context) == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (trip.items.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: _ringLift(context) ?? 0),
                        child: BasketProgress(trip.items),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Already large: grows less than body text,
                          // so the list's name still fits on one line.
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: _titleMaxScale,
                            child: switch (trip.list) {
                              null => Text(
                                strings.appTitle,
                                style: _titleStyle,
                              ),
                              final list => InkWell(
                                onTap: () => _rename(context, list),
                                child: Text(
                                  strings.listTitle(list.name),
                                  style: _titleStyle,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            },
                          ),
                          const ShopSwitcher(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: MultiBlocListener(
          listeners: [
            // The walking order follows the shop map, so re-walk the list
            // whenever the map changes, filing what waited for a new aisle.
            BlocListener<ShopCubit, ShopState>(
              listener: (context, _) => context
                  .read<ShoppingTripCubit>()
                  .fileUnfiled(context.spokenLocale),
            ),
            // A microphone that heard nothing says so, rather than going
            // quiet as if it had not worked.
            BlocListener<ShoppingTripCubit, TripState>(
              listenWhen: (_, trip) => trip.heardNothing,
              listener: (context, _) => ScaffoldMessenger.of(context)
                  .showSnackBar(
                    SnackBar(
                      content: Text(AppLocalizations.of(context).heardNothing),
                    ),
                  ),
            ),
            // One that could not listen says why, and what to do about it.
            BlocListener<ShoppingTripCubit, TripState>(
              listenWhen: (_, trip) => trip.microphoneTrouble != null,
              listener: (context, trip) {
                final strings = AppLocalizations.of(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(switch (trip.microphoneTrouble!) {
                      MicrophoneTrouble.denied => strings.microphoneDenied,
                      MicrophoneTrouble.unavailable =>
                        strings.speechUnavailable,
                      MicrophoneTrouble.failed => strings.microphoneFailed,
                    }),
                  ),
                );
              },
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Suggestions(),
              Expanded(
                child: CarriedItem(
                  child: BlocBuilder<ShoppingTripCubit, TripState>(
                    builder: (context, trip) => trip.items.isEmpty
                        ? const _EmptyTrip()
                        : ListView(
                            padding: clearOfAddButtons,
                            children: [
                              if (trip.items.every(
                                (item) => item.status != ItemStatus.pending,
                              ))
                                const AllInBasket(),
                              for (final (aisle, items) in _byAisle(
                                trip.items,
                                context.watch<ShopCubit>().state.active,
                                carrying: CarriedItem.of(context).value != null,
                              ))
                                AisleCard(aisle: aisle, items: items),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Both ways of adding share one bar along the thumb: speaking, the
        // usual way, takes most of it.
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: const AddBar(),
      ),
    );
  }

  /// The ring's height at the usual font size, grown by however much
  /// taller the list's name and shop are at the shopper's font size, and by
  /// however much the shop switcher's tap target is taller than its name.
  static double _headerHeight(BuildContext context) =>
      BasketProgress.size + 10 + _grown(context) + _switcherGain(context);

  /// How much taller the shop switcher's tap target is than the shop's name
  /// with a little room around it.
  static double _switcherGain(BuildContext context) => math.max(
    0,
    kMinInteractiveDimension -
        _lineOf(
          context,
          Theme.of(context).textTheme.titleSmall,
          TextScaler.noScaling,
        ) -
        8,
  );

  /// The room below the shop switcher, whose tap target already leaves some
  /// around the shop's name: 10 less than without it.
  static const double _below = 6;

  /// How far the ring sits below the top of the list's name to be centred
  /// on it, or null at the usual font size, where it spans name and shop.
  static double? _ringLift(BuildContext context) => _grown(context) == 0
      ? null
      : math.max(0, (_titleLine(context) - BasketProgress.size) / 2);

  /// How much taller the list's name and shop are than at the usual size.
  static double _grown(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final shop = Theme.of(context).textTheme.titleSmall;
    final grown =
        _titleLine(context) +
        _lineOf(context, shop, scaler) -
        _titleLine(context, TextScaler.noScaling) -
        _lineOf(context, shop, TextScaler.noScaling);
    return math.max(0, grown);
  }

  /// The height of the list's name, at [scaler] or the shopper's font size.
  static double _titleLine(BuildContext context, [TextScaler? scaler]) =>
      _lineOf(
        context,
        _titleStyle,
        (scaler ?? MediaQuery.textScalerOf(context)).clamp(
          maxScaleFactor: _titleMaxScale,
        ),
      );

  /// The height of one line in [style] at [scaler].
  static double _lineOf(
    BuildContext context,
    TextStyle? style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'Ag',
        style: Theme.of(context).textTheme.bodyMedium?.merge(style),
      ),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// How much the list's name grows at most with the shopper's font size.
  static const double _titleMaxScale = 1.5;

  static const TextStyle _titleStyle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  /// What is left to find on [list], one line each in walking order, under
  /// the list's name: what a message to whoever does the shopping reads.
  static String _asText(
    AppLocalizations strings,
    ShoppingList list,
    List<ShoppingItem> items,
  ) => [
    strings.listTitle(list.name),
    for (final item in items)
      if (item.status == ItemStatus.pending) '- ${strings.itemTitle(item)}',
  ].join('\n');

  /// The walk, one stop per aisle: items in walking order are cut wherever
  /// the aisle changes.
  /// While an item is carried, the aisles holding nothing yet follow, empty,
  /// to be dropped on.
  static List<(StoreSection?, List<ShoppingItem>)> _byAisle(
    List<ShoppingItem> items,
    StoreLayout? shop, {
    required bool carrying,
  }) {
    final stops = <(StoreSection?, List<ShoppingItem>)>[];
    for (final item in items) {
      final aisle = shop?.sections
          .where((section) => section.id == item.sectionId)
          .firstOrNull;
      if (stops.lastOrNull case (final last, final taken) when last == aisle) {
        taken.add(item);
      } else {
        stops.add((aisle, [item]));
      }
    }
    if (carrying) {
      final held = {for (final item in items) item.sectionId};
      for (final section in shop?.sections ?? const <StoreSection>[]) {
        if (!held.contains(section.id)) stops.add((section, []));
      }
    }
    return stops;
  }

  /// Ends the trip, once the shopper agreed to drop what is still to be
  /// found: it is not carried to the next list.
  Future<void> _finish(BuildContext context, ShoppingList list) async {
    final dropped = list.items
        .where((item) => item.status == ItemStatus.pending)
        .length;
    if (dropped > 0) {
      final strings = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.finishTripQuestion),
          content: Text(strings.finishTripDrops(dropped)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings.finishTrip),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    await finishTrip(context);
  }

  Future<void> _rename(BuildContext context, ShoppingList list) async {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final name = await TextPrompt.ask(
      context,
      title: strings.renameList,
      fieldLabel: strings.listName,
      confirmLabel: strings.save,
      read: _listName,
      initialText: strings.listTitle(list.name),
    );
    if (name != null) await trip.rename(name);
  }

  static CustomListName? _listName(String text) {
    try {
      return CustomListName(text);
    } on BlankListName {
      return null;
    }
  }
}

/// What the trip shows before anything is listed: a basket waiting to be
/// filled, and how to start.
class _EmptyTrip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            CircleAvatar(
              radius: 56,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.shopping_basket_outlined,
                size: 52,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              AppLocalizations.of(context).emptyTrip,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
