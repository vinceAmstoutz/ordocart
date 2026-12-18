import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

/// The item the shopper is carrying to another aisle, if any.
///
/// While one is carried, the walk also shows the aisles that hold nothing
/// yet, so the item can be dropped on any of them.
class CarriedItem extends StatefulWidget {
  /// Lets [child] carry items.
  const new({required this.child, super.key});

  /// What can carry items.
  final Widget child;

  /// What [context] is carrying now; listened to by whoever asks.
  static ValueNotifier<ShoppingItem?> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Carried>()!.notifier!;

  @override
  State<CarriedItem> createState() => _CarriedItemState();
}

class _CarriedItemState extends State<CarriedItem> {
  final ValueNotifier<ShoppingItem?> _carried = ValueNotifier(null);

  @override
  void dispose() {
    _carried.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Carried(notifier: _carried, child: widget.child);
}

class _Carried extends InheritedNotifier<ValueNotifier<ShoppingItem?>> {
  const new({required super.notifier, required super.child});
}
