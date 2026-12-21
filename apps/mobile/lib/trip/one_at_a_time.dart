import 'package:material_ui/material_ui.dart';

/// A button whose action runs once at a time: tapped again while it is
/// still at work, as a hurried thumb does, it does nothing more.
class OneAtATime extends StatefulWidget {
  /// Builds with [builder] a button that runs [action].
  const new({required this.action, required this.builder, super.key});

  /// What a tap does.
  final Future<void> Function() action;

  /// The button, handed what to call on a tap, or null while the action
  /// runs, which leaves it disabled.
  final Widget Function(BuildContext context, VoidCallback? onPressed) builder;

  @override
  State<OneAtATime> createState() => _OneAtATimeState();
}

class _OneAtATimeState extends State<OneAtATime> {
  var _running = false;

  Future<void> _run() async {
    // A second tap can come before the button is redrawn disabled.
    if (_running) return;
    setState(() => _running = true);
    try {
      await widget.action();
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _running ? null : _run);
}
