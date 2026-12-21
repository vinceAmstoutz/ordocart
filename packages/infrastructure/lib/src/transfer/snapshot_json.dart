import 'dart:convert';

import 'package:application/application.dart';
import 'package:domain/domain.dart';

/// Writes a snapshot as JSON and reads it back, so a file made on one phone
/// opens on another.
abstract final class SnapshotJson {
  /// The shape of the file; a file of another shape is refused.
  static const int _version = 1;

  /// The JSON text of [snapshot].
  static String encode(Snapshot snapshot) => jsonEncode({
    'version': _version,
    'shops': [for (final shop in snapshot.shops) _shop(shop)],
    'lists': [for (final list in snapshot.lists) _list(list)],
    'aisles': [
      for (final aisle in snapshot.aisles)
        {
          'label': aisle.label.value,
          'sectionId': aisle.sectionId.value,
          'shopId': aisle.layoutId.value,
        },
    ],
  });

  /// The snapshot written in [text].
  ///
  /// Throws a [FormatException] when [text] is not a snapshot, a
  /// [NewerSnapshot] when it is one of a shape newer than this app reads.
  static Snapshot decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      final version = json['version'];
      if (version is int && version > _version) throw const NewerSnapshot();
      if (version != _version) {
        throw const FormatException('Not an OrdoCart file');
      }
      return Snapshot(
        shops: [for (final shop in json['shops']! as List) _readShop(shop)],
        lists: [for (final list in json['lists']! as List) _readList(list)],
        // Files written before learned aisles were kept have none.
        aisles: switch (json['aisles']) {
          final List<Object?> aisles => [
            for (final aisle in aisles)
              _readAisle(aisle! as Map<String, Object?>),
          ],
          _ => const <RememberedAisle>[],
        },
      );
    } on FormatException {
      rethrow;
      // A value the domain refuses, such as a blank name or a zero amount.
    } on Exception {
      throw const FormatException('Not an OrdoCart file');
      // A file of the wrong shape fails a cast or a lookup somewhere in it.
      // ignore: avoid_catching_errors
    } on Error {
      throw const FormatException('Not an OrdoCart file');
    }
  }

  static Map<String, Object?> _shop(StoreLayout shop) => {
    'id': shop.id.value,
    'name': shop.name.value,
    'sections': [
      for (final section in shop.sections)
        {
          'id': section.id.value,
          'name': section.name.value,
          'seededFrom': section.seededFrom?.name,
        },
    ],
  };

  static Map<String, Object?> _list(ShoppingList list) => {
    'id': list.id.value,
    'status': list.status.name,
    'shopId': list.shopId?.value,
    ...switch (list.name) {
      PeriodListName(:final month, :final year) => {
        'month': month,
        'year': year,
      },
      CustomListName(:final value) => {'name': value},
    },
    'items': [
      for (final item in list.items)
        {
          'id': item.id.value,
          'label': item.label.value,
          // JSON has no infinity: an amount past counting is written as one.
          'amount': item.quantity.amount.isFinite ? item.quantity.amount : 1,
          'unit': item.quantity.unit.name,
          'status': item.status.name,
          'sectionId': item.sectionId?.value,
          'note': item.note,
        },
    ],
  };

  static StoreLayout _readShop(Object? json) {
    final shop = json! as Map<String, Object?>;
    return StoreLayout(
      id: Id<StoreLayout>(shop['id']! as String),
      name: SectionName(shop['name']! as String),
      sections: [
        for (final section in shop['sections']! as List)
          _readSection(section! as Map<String, Object?>),
      ],
    );
  }

  static StoreSection _readSection(Map<String, Object?> section) =>
      StoreSection(
        id: Id<StoreSection>(section['id']! as String),
        name: SectionName(section['name']! as String),
        seededFrom: switch (section['seededFrom']) {
          final String seeded => SeededSection.values.byName(seeded),
          _ => null,
        },
      );

  static RememberedAisle _readAisle(Map<String, Object?> aisle) =>
      RememberedAisle(
        label: ItemLabel(aisle['label']! as String),
        sectionId: Id<StoreSection>(aisle['sectionId']! as String),
        layoutId: Id<StoreLayout>(aisle['shopId']! as String),
      );

  static ShoppingList _readList(Object? json) {
    final list = json! as Map<String, Object?>;
    return ShoppingList.restored(
      id: Id<ShoppingList>(list['id']! as String),
      name: switch (list['name']) {
        final String name => CustomListName(name),
        _ => PeriodListName(
          month: list['month']! as int,
          year: list['year']! as int,
        ),
      },
      status: ListStatus.values.byName(list['status']! as String),
      shopId: switch (list['shopId']) {
        final String shop => Id<StoreLayout>(shop),
        _ => null,
      },
      items: [
        for (final item in list['items']! as List)
          _readItem(item! as Map<String, Object?>),
      ],
    );
  }

  static ShoppingItem _readItem(Map<String, Object?> item) =>
      ShoppingItem.restored(
        id: Id<ShoppingItem>(item['id']! as String),
        label: ItemLabel(item['label']! as String),
        quantity: Quantity(
          (item['amount']! as num).toDouble(),
          MeasurementUnit.values.byName(item['unit']! as String),
        ),
        status: ItemStatus.values.byName(item['status']! as String),
        sectionId: switch (item['sectionId']) {
          final String section => Id<StoreSection>(section),
          _ => null,
        },
        // Files written before notes were kept have none.
        note: switch (item['note']) {
          final String note => note,
          _ => null,
        },
      );
}
