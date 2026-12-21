import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/attempt.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/settings/licenses.dart';
import 'package:ordocart/settings/privacy_page.dart';
import 'package:ordocart/settings/transfer_page.dart';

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

  /// The font scale past which the language's title needs the whole width.
  static const double _largeText = 1.3;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = context.watch<LanguageCubit>();
    final gestures = context.watch<GestureCubit>();
    final large = MediaQuery.textScalerOf(context).scale(1) > _largeText;
    final choice = DropdownButton<SpokenLocale?>(
      isExpanded: large,
      value: (language.state?.followsDevice ?? true)
          ? null
          : language.state?.locale,
      onChanged: (chosen) => attempt(
        context,
        () =>
            chosen == null ? language.followDevice() : language.choose(chosen),
      ),
      items: [
        DropdownMenuItem(child: Text(strings.systemLanguage)),
        for (final MapEntry(key: value, value: name) in _endonyms.entries)
          DropdownMenuItem(value: value, child: Text(name)),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListView(
        children: [
          // Beside its title, unless the font is so large that the title
          // needs the whole width: then under it, as the swipe side is.
          ListTile(
            title: Text(strings.language),
            subtitle: large ? choice : null,
            trailing: large ? null : choice,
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
                    attempt(context, () => gestures.deleteOn(chosen.single)),
              ),
            ),
          ),
          // Rarely needed, so behind one entry of its own.
          ListTile(
            leading: const Icon(Icons.import_export),
            title: Text(strings.exportAndImport),
            subtitle: Text(strings.exportAndImportHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TransferPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(strings.privacyPolicy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PrivacyPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(strings.licenses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              creditBundledWorks();
              showLicensePage(
                context: context,
                applicationName: strings.appTitle,
              );
            },
          ),
        ],
      ),
    );
  }
}
