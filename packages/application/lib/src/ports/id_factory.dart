import 'package:domain/domain.dart';

/// Allocates identities for new entities.
///
/// A port because identity generation is infrastructure: the domain decides
/// what exists, not what it is called internally.
abstract interface class IdFactory {
  /// A fresh identifier for an entity of type [T].
  Id<T> create<T>();
}
