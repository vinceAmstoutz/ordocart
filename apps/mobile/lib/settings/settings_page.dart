import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// Where the shopper tunes the app.
class SettingsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  /// Each language, named in itself so anyone can find their own.
  static const Map<SpokenLocale, String> _endonyms = {
    SpokenLocale.frenchFrance: 'Français',
    SpokenLocale.englishUs: 'English (US)',
    SpokenLocale.englishUk: 'English (UK)',
    SpokenLocale.spanishSpain: 'Español',
    SpokenLocale.germanGermany: 'Deutsch',
  };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = context.watch<LanguageCubit>();
    final gestures = context.watch<GestureCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(strings.language),
            trailing: DropdownButton<SpokenLocale?>(
              value: (language.state?.followsDevice ?? true)
                  ? null
                  : language.state?.locale,
              onChanged: (chosen) => chosen == null
                  ? language.followDevice()
                  : language.choose(chosen),
              items: [
                DropdownMenuItem(child: Text(strings.systemLanguage)),
                for (final MapEntry(key: value, value: name)
                    in _endonyms.entries)
                  DropdownMenuItem(value: value, child: Text(name)),
              ],
            ),
          ),
          ListTile(
            title: Text(strings.deleteBySwipe),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<SwipeSide>(
                segments: [
                  ButtonSegment(
                    value: SwipeSide.left,
                    label: Text(strings.swipeLeft),
                  ),
                  ButtonSegment(
                    value: SwipeSide.right,
                    label: Text(strings.swipeRight),
                  ),
                ],
                selected: {gestures.state},
                onSelectionChanged: (chosen) =>
                    gestures.deleteOn(chosen.single),
              ),
            ),
          ),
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
    final Imported? imported;
    try {
      imported = await context.read<TransferCubit>().import();
    } on FormatException {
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
