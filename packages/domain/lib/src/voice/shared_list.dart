import 'package:meta/meta.dart';

/// A list another app shared as text, one thing per line, each perhaps behind
/// a bullet, a box or a number: "- milk", "☐ eggs", "1. bread".
@immutable
final class SharedList {
  /// Reads [text] as shared.
  factory of(String text) => SharedList._([
    for (final line in text.split('\n'))
      if (line.trim().replaceFirst(_marker, '').trim() case final item
          when item.isNotEmpty)
        item,
  ]);

  const new _(this.items);

  /// A bullet, a box, ticked or not, or a number with its dot or bracket,
  /// or a bullet and then a box, as in a Markdown checklist: "- [ ] milk".
  ///
  /// A number marker needs a space or the line's end after it: "1.5 kg" is
  /// an amount.
  static final RegExp _marker = RegExp(
    r'^(?:[-*•·–◦▪‣●○]\s*)?(?:\[[ xX]?\]\s*|[☐☑✓✔]\s*|\d+[.)](?:\s+|$))?',
  );

  /// The things on it, in order, without their markers.
  final List<String> items;

  /// The things on it as the shopper would type them: "milk, 2 bread".
  String get typed => items.join(', ');
}
