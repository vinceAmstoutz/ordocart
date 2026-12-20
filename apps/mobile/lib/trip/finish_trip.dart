import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Finishes the trip, offering to undo it: the list goes away at once, and a
/// tap made by mistake at the till should not cost the shopper their list.
Future<void> finishTrip(BuildContext context) async {
  final trip = context.read<ShoppingTripCubit>();
  final strings = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final finished = await trip.finish();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(strings.tripFinished),
        // Goes away on its own, as Android's offers to undo do.
        persist: false,
        action: SnackBarAction(
          label: strings.undo,
          onPressed: () => trip.reopen(finished),
        ),
      ),
    );
}
