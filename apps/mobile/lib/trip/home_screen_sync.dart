import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/trip/item_menu.dart';
import 'package:ordocart/trip/item_title.dart';
import 'package:ordocart/trip/list_title.dart';

/// Keeps the home screen widget showing what is left to find, in the app's
/// language, while [child] is shown.
class HomeScreenSync extends StatefulWidget {
  /// Keeps the widget in step while [child] is shown.
  const new({required this.child, super.key});

  /// What is shown.
  final Widget child;

  @override
  State<HomeScreenSync> createState() => _HomeScreenSyncState();
}

class _HomeScreenSyncState extends State<HomeScreenSync> {
  // What was ticked on the widget is ticked off here when the app opens and
  // whenever it comes back to the front.
  late final AppLifecycleListener _lifecycle;

  /// The item whose menu was tapped on the widget, for its menu to open.
  final _opened = ValueNotifier<Id<ShoppingItem>?>(null);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _takeTicks);
    _takeTicks();
    context.read<ShoppingTripCubit>().openFromHomeScreen(
      (itemId) => _opened.value = itemId,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _opened.dispose();
    super.dispose();
  }

  void _takeTicks() => unawaited(
    context.read<ShoppingTripCubit>().tickWhatWasTickedOnHomeScreen(),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Shown again whenever the language changes, to retranslate it.
    _show(context.read<ShoppingTripCubit>().state);
  }

  void _show(TripState trip) {
    final strings = AppLocalizations.of(context);
    unawaited(
      context.read<ShoppingTripCubit>().showOnHomeScreen(
        HomeScreenList(
          title: switch (trip.list) {
            final list? => strings.listTitle(list.name),
            null => strings.appTitle,
          },
          items: [
            for (final item in trip.items)
              if (item.status == ItemStatus.pending)
                HomeScreenItem(
                  id: item.id.value,
                  text: strings.itemTitle(item),
                  tick: strings.tickOffOnWidget(strings.itemTitle(item)),
                  menu: strings.moreForOnWidget(strings.itemTitle(item)),
                ),
          ],
          empty: strings.nothingLeftToFind,
          emptyHint: strings.widgetEmptyHint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ShoppingTripCubit, TripState>(
        listener: (_, trip) => _show(trip),
        child: OpenedItem(opened: _opened, child: widget.child),
      );
}
