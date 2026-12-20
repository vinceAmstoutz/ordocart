import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';

/// A ring that fills as the list goes into the basket.
class BasketProgress extends StatelessWidget {
  /// Shows how much of [items] is in the basket.
  const new(this.items, {super.key});

  /// Everything on the list.
  final List<ShoppingItem> items;

  /// How wide the ring is drawn.
  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = items.length;
    final inBasket = items
        .where((item) => item.status == ItemStatus.inBasket)
        .length;
    return Semantics(
      label: AppLocalizations.of(context).basketProgress(inBasket, total),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: inBasket / total,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              color: colors.primary,
              backgroundColor: colors.primaryContainer,
            ),
            // Shrinks to stay inside the ring at the largest font sizes.
            Padding(
              padding: const EdgeInsets.all(8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$inBasket/$total',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
