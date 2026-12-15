import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:uuid/uuid.dart';

/// Allocates random (version 4) UUIDs, so identities never collide across
/// lists, shops or devices.
final class UuidIdFactory implements IdFactory {
  /// Creates the factory.
  new([Uuid uuid = const Uuid()]) : _uuid = uuid;

  final Uuid _uuid;

  @override
  Id<T> create<T>() => Id<T>(_uuid.v4());
}
