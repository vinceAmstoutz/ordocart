import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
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
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Shown again whenever the language changes, to retranslate it.
    _show(context.read<ShoppingTripCubit>().state);
  }

  void _show(TripState trip) {
    final strings = AppLocalizations.of(context);
    final left = [
      for (final item in trip.items)
        if (item.status == ItemStatus.pending) strings.itemTitle(item),
    ];
    unawaited(
      context.read<ShoppingTripCubit>().showOnHomeScreen(switch (trip.list) {
        final list? => strings.listTitle(list.name),
        null => strings.appTitle,
      }, left.isEmpty ? [strings.nothingLeftToFind] : left),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ShoppingTripCubit, TripState>(
        listener: (_, trip) => _show(trip),
        child: widget.child,
      );
}
