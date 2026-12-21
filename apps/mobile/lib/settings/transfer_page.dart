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
    return BlocListener<TransferCubit, TransferState>(
      listener: _tell,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.exportAndImport)),
        // Neither way is offered while a file picker is open.
        body: BlocBuilder<TransferCubit, TransferState>(
          builder: (context, transfer) => ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: Text(strings.exportEverything),
                enabled: transfer is! TransferWorking,
                onTap: () => context.read<TransferCubit>().export(),
              ),
              ListTile(
                leading: const Icon(Icons.download),
                title: Text(strings.importEverything),
                enabled: transfer is! TransferWorking,
                onTap: () => context.read<TransferCubit>().import(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Says how saving or adding a file went; once a file is added, shows its
  /// lists and shops first.
  Future<void> _tell(BuildContext context, TransferState transfer) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
    switch (transfer) {
      case TransferExported():
        say(strings.exported);
      case TransferImported(:final imported):
        final trip = context.read<ShoppingTripCubit>();
        final shop = context.read<ShopCubit>();
        await trip.load();
        await shop.load();
        say(strings.imported(imported.lists, imported.shops));
      case TransferFailed(:final reason):
        say(switch (reason) {
          TransferFailure.notSaved => strings.exportFailed,
          TransferFailure.notAnExport => strings.notAnExport,
          TransferFailure.tooLarge => strings.tooLargeExport,
          TransferFailure.newerExport => strings.newerExport,
          TransferFailure.notAdded => strings.importFailed,
        });
      case TransferIdle() || TransferWorking():
        break;
    }
  }
}
