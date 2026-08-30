import 'package:meta/meta.dart';

import '../shared/id.dart';
import 'section_name.dart';

/// One part of a shop, as a shopper walks past it.
@immutable
class StoreSection {
  /// Creates a section.
  const StoreSection({required this.id, required this.name});

  /// Identity.
  final Id<StoreSection> id;

  /// What this part of the shop is called.
  final SectionName name;

  @override
  bool operator ==(Object other) => other is StoreSection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
