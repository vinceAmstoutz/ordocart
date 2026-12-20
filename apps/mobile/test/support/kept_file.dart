import 'package:application/application.dart';

/// A file the shopper would pick, kept in memory instead of on the phone.
class KeptFile implements SnapshotFile {
  /// What was last saved, if anything.
  Snapshot? saved;

  /// What the shopper picks when asked to open a file; null as if they
  /// backed out.
  Snapshot? picked;

  @override
  Future<void> save(Snapshot snapshot) async => saved = snapshot;

  @override
  Future<Snapshot?> open() async => picked;
}
