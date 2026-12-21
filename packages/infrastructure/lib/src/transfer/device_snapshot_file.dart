import 'dart:convert';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:file_picker/file_picker.dart';
import 'package:infrastructure/src/transfer/snapshot_json.dart';

/// A JSON file the shopper picks through the phone's own file dialogs, so it
/// can sit in any folder or cloud drive they use.
class DeviceSnapshotFile implements SnapshotFile {
  /// The most bytes a file is read for: years of lists take a fraction of it.
  static const int largestFile = 10 * 1024 * 1024;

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
    return SnapshotJson.decode(utf8.decode(await _bytesOf(file)));
  }

  /// The bytes of [file], refused past [largestFile]: no file the app saved
  /// is that big, and reading one whole could use up the phone's memory.
  Future<Uint8List> _bytesOf(PlatformFile file) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      bytes.add(chunk);
      if (bytes.length > largestFile) {
        throw const FormatException('Too big to be an OrdoCart file');
      }
    }
    return bytes.takeBytes();
  }
}
