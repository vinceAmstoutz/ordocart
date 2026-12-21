import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/shop_picker.dart';

/// Shows whose list is on screen, and switches to another shop's list.
class ShopSwitcher extends StatelessWidget {
  /// Creates the switcher.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final shops = context.watch<ShopCubit>().state;
    final active = shops.active;
    if (active == null) return const SizedBox.shrink();
    return Tooltip(
      message: strings.activeShop,
      child: InkWell(
        onTap: () => _switch(context, shops.shops),
        borderRadius: BorderRadius.circular(8),
        // A full tap target, however small the shop's name is drawn.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              Flexible(
                child: Text(
                  active.name.value,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.expand_more,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _switch(BuildContext context, List<StoreLayout> shops) async {
    final shop = context.read<ShopCubit>();
    final strings = AppLocalizations.of(context);
    final chosen = await showDialog<StoreLayout>(
      context: context,
      builder: (_) => ShopPicker(title: strings.activeShop, shops: shops),
    );
    if (chosen != null) await shop.choose(chosen.id);
  }
}
