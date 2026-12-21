import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Saves the lists and shops to a file, or adds those of a file, to move
/// them to another phone.
class TransferPage extends StatelessWidget {
  /// Shows both ways.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.exportAndImport)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(strings.exportEverything),
            onTap: () => context.read<TransferCubit>().export(),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: Text(strings.importEverything),
            onTap: () => _import(context),
          ),
        ],
      ),
    );
  }

  /// Adds the lists and shops of a file, then shows them and says how many.
  Future<void> _import(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final trip = context.read<ShoppingTripCubit>();
    final shop = context.read<ShopCubit>();
    final transfer = context.read<TransferCubit>();
    final imported = await transfer.import();
    if (transfer.state is TransferFailed) {
      messenger.showSnackBar(SnackBar(content: Text(strings.notAnExport)));
      return;
    }
    if (imported == null) return;
    await trip.load();
    await shop.load();
    messenger.showSnackBar(
      SnackBar(content: Text(strings.imported(imported.lists, imported.shops))),
    );
  }
}
