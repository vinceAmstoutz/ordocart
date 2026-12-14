import 'package:domain/src/shared/id.dart';
import 'package:domain/src/store/section_name.dart';
import 'package:meta/meta.dart';

/// The aisles a shop is seeded with on first run.
///
/// A key rather than a name, for the same reason a generated list name is a
/// period rather than text: 'frozen' is spelled four ways across the supported
/// languages, and switching language must relabel the seeded aisles without
/// touching any the shopper renamed themselves.
enum SeededSection {
  /// Fruit and vegetables.
  produce,

  /// Bread and pastry.
  bakery,

  /// Meat.
  butcher,

  /// Fish.
  fishmonger,

  /// Milk, cheese, eggs.
  dairy,

  /// Frozen food.
  frozen,

  /// Tins, pasta, rice, flour.
  dryGoods,

  /// Drinks.
  drinks,

  /// Cleaning and kitchen.
  household,

  /// Soap, shampoo, toothpaste.
  hygiene,

  /// Pet food.
  pets,
}

/// One part of a shop, as a shopper walks past it.
@immutable
class StoreSection {
  /// Creates a section.
  const new({required this.id, required this.name, this.seededFrom});

  /// Identity.
  final Id<StoreSection> id;

  /// What this part of the shop is called.
  ///
  /// For a seeded section this is a fallback: the presentation layer prefers
  /// the translation of [seededFrom] when there is one.
  final SectionName name;

  /// The seed this section came from, or null when the shopper named it.
  final SeededSection? seededFrom;

  /// Returns this section renamed to [newName], no longer tracking its seed.
  StoreSection renamedTo(SectionName newName) =>
      StoreSection(id: id, name: newName);

  @override
  bool operator ==(Object other) => other is StoreSection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
