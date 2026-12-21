import 'package:application/application.dart';

/// A file the shopper would pick, kept in memory instead of on the phone.
class KeptFile implements SnapshotFile {
  /// What was last saved, if anything.
  Snapshot? saved;

  /// What the shopper picks when asked to open a file; null as if they
  /// backed out.
  Snapshot? picked;

  /// Whether the picked file is something else than a saved snapshot.
  bool unreadable = false;

  @override
  Future<bool> save(Snapshot snapshot) async {
    saved = snapshot;
    return true;
  }

  @override
  Future<Snapshot?> open() async {
    if (unreadable) throw const FormatException('Not an OrdoCart file');
    return picked;
  }
}
