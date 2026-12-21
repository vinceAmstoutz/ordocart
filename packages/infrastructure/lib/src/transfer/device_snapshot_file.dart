import 'dart:convert';

import 'package:application/application.dart';
import 'package:file_picker/file_picker.dart';
import 'package:infrastructure/src/transfer/snapshot_json.dart';

/// A JSON file the shopper picks through the phone's own file dialogs, so it
/// can sit in any folder or cloud drive they use.
class DeviceSnapshotFile implements SnapshotFile {
  @override
  Future<bool> save(Snapshot snapshot) async =>
      await FilePicker.saveFile(
        fileName: 'ordocart.json',
        bytes: utf8.encode(SnapshotJson.encode(snapshot)),
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<Snapshot?> open() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return SnapshotJson.decode(utf8.decode(await file.readAsBytes()));
  }
}
