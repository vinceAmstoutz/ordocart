import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/text_prompt.dart';
import 'package:ordocart/trip/shop_choice.dart';

/// The two ways of adding to the list, side by side along the thumb:
/// speaking, the usual way, takes most of the bar.
class AddBar extends StatelessWidget {
  /// Creates the bar.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: colors.inverseSurface,
        shape: const StadiumBorder(),
        elevation: 6,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            spacing: 4,
            children: [
              Flexible(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onInverseSurface,
                    minimumSize: const Size(0, 56),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => _type(context),
                  icon: const Icon(Icons.edit),
                  label: _OneLine(strings.typeItems),
                ),
              ),
              Expanded(
                child: BlocSelector<ShoppingTripCubit, TripState, bool>(
                  selector: (trip) => trip.isListening,
                  builder: (context, isListening) => FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.onSecondaryContainer,
                      minimumSize: const Size.fromHeight(60),
                      textStyle: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    onPressed: isListening
                        ? context.read<ShoppingTripCubit>().stopListening
                        : () => _listen(context),
                    icon: Icon(isListening ? Icons.stop : Icons.mic),
                    label: _OneLine(
                      isListening ? strings.listening : strings.speak,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _listen(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    if (await shopChosenFor(context)) await trip.listen(language);
  }

  Future<void> _type(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    final strings = AppLocalizations.of(context);
    if (!await shopChosenFor(context)) return;
    if (!context.mounted) return;
    final typed = await TextPrompt.ask(
      context,
      title: strings.typeItems,
      fieldLabel: strings.items,
      confirmLabel: strings.add,
      // A pasted list, one thing per line, is read as one item a line.
      read: (text) => typedText(SharedList.of(text).typed),
      keepsLines: true,
    );
    if (typed != null) await trip.type(typed, language);
  }
}

/// A button label kept on one line: a long translation shrinks to fit.
class _OneLine extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
