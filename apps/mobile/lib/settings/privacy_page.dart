import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// The privacy policy, in the language of the app.
///
/// Bundled with the app, which has no internet access: the files under
/// `assets/privacy` are copies of those published under `docs/privacy`.
class PrivacyPage extends StatelessWidget {
  /// Shows the policy.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).privacyPolicy)),
      body: FutureBuilder<String>(
        // Read afresh each time: the page is rarely opened, so the text need
        // not stay in memory.
        future: DefaultAssetBundle.of(context)
            .loadString('assets/privacy/$language.md', cache: false),
        builder: (context, policy) => switch (policy.data) {
          null => const Center(child: CircularProgressIndicator()),
          final String text => _Policy(text),
        },
      ),
    );
  }
}

/// The policy's Markdown, shown as headings and paragraphs.
class _Policy extends StatelessWidget {
  const new(this.markdown);

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final text = TextTheme.of(context);
    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final block in markdown.trim().split(RegExp(r'\n\s*\n')))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: switch (block) {
                final String title when title.startsWith('# ') => Text(
                  title.substring(2),
                  style: text.headlineSmall,
                ),
                final String heading when heading.startsWith('## ') => Text(
                  heading.substring(3),
                  style: text.titleMedium,
                ),
                // Lines wrapped in the file flow into one paragraph, and
                // file names lose their code marks.
                final String paragraph => Text(
                  paragraph
                      .split(RegExp(r'\s*\n\s*'))
                      .join(' ')
                      .replaceAll('`', ''),
                ),
              },
            ),
        ],
      ),
    );
  }
}
