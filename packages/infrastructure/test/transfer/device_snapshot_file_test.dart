import 'dart:convert';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A file the shopper picked, holding [_text]; only its bytes are read.
final class _PickedFile extends PlatformFile {
  new(this._text);

  final String _text;

  @override
  String get name => 'ordocart.json';

  @override
  Uri get uri => Uri.parse('content://downloads/ordocart.json');

  @override
  Stream<Uint8List> readAsByteStream() =>
      Stream<Uint8List>.value(utf8.encode(_text));

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Only the bytes of a picked file are read.');
}

/// A file far bigger than any the app saves, read a megabyte at a time.
final class _HugeFile extends _PickedFile {
  new() : super('');

  /// How many megabytes were read from it.
  int megabytesRead = 0;

  @override
  Future<Uint8List> readAsBytes() =>
      throw StateError('The whole file was read at once.');

  @override
  Stream<Uint8List> readAsByteStream() async* {
    while (true) {
      megabytesRead++;
      yield Uint8List(1024 * 1024);
    }
  }
}

/// The phone's file dialogs, keeping what was saved and handing back what
/// the shopper picks.
class _FileDialogs extends FilePickerPlatform with MockPlatformInterfaceMixin {
  ({String fileName, String mimeType, String text})? saved;

  PlatformFile? picked;

  /// Whether the shopper backs out of naming the file to save.
  bool backsOut = false;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    Object? dialogTitle,
    Object? initialDirectory,
    Object? allowedExtensions,
    Object? onFileSaving,
    Object? darwinOptions,
    Object? windowsOptions,
    Object? linuxOptions,
    Object? webOptions,
  }) async {
    if (backsOut) return null;
    saved = (fileName: fileName, mimeType: mimeType, text: utf8.decode(bytes));
    return Uri.parse('content://downloads/$fileName');
  }

  @override
  Future<PlatformFile?> pickFile({
    Object? dialogTitle,
    Object? initialDirectory,
    Object? type,
    Object? allowedExtensions,
    Object? onFileLoading,
    Object? compressionQuality,
    Object? androidOptions,
    Object? darwinOptions,
    Object? windowsOptions,
    Object? linuxOptions,
    Object? webOptions,
  }) async => picked;
}

final Snapshot _oneList = Snapshot(
  lists: [
    ShoppingList.opened(
      id: Id<ShoppingList>('l1'),
      name: PeriodListName(month: 12, year: 2026),
    ),
  ],
  shops: const [],
);

void main() {
  late _FileDialogs dialogs;

  setUp(() {
    dialogs = _FileDialogs();
    FilePickerPlatform.instance = dialogs;
  });

  test('saves the snapshot as a JSON file the shopper names', () async {
    expect(await DeviceSnapshotFile().save(_oneList), isTrue);

    expect(dialogs.saved?.fileName, 'ordocart.json');
    expect(dialogs.saved?.mimeType, 'application/json');
    expect(dialogs.saved?.text, SnapshotJson.encode(_oneList));
  });

  test('says nothing was saved when the shopper backs out', () async {
    dialogs.backsOut = true;

    expect(await DeviceSnapshotFile().save(_oneList), isFalse);
  });

  test('reads the snapshot in the file the shopper picks', () async {
    dialogs.picked = _PickedFile(SnapshotJson.encode(_oneList));

    final read = await DeviceSnapshotFile().open();

    expect(read?.lists.single.id, Id<ShoppingList>('l1'));
  });

  test('reads nothing when the shopper picks no file', () async {
    expect(await DeviceSnapshotFile().open(), isNull);
  });

  test('refuses a file too big to be one it saved, without reading it '
      'all', () async {
    final huge = _HugeFile();
    dialogs.picked = huge;

    await expectLater(
      DeviceSnapshotFile().open(),
      throwsA(isA<SnapshotTooLarge>()),
    );
    // Ten megabytes are read, and the one that goes past them.
    expect(huge.megabytesRead, 11);
  });

  test('reads a file as big as it takes', () async {
    final json = SnapshotJson.encode(_oneList);
    dialogs.picked = _PickedFile(json.padRight(DeviceSnapshotFile.largestFile));

    final read = await DeviceSnapshotFile().open();

    expect(read?.lists.single.id, Id<ShoppingList>('l1'));
  });

  test('tells a file it never made from one a newer app made', () async {
    dialogs.picked = _PickedFile('{"version": 2, "shops": [], "lists": []}');
    await expectLater(
      DeviceSnapshotFile().open(),
      throwsA(isA<NewerSnapshot>()),
    );

    dialogs.picked = _PickedFile('a shopping list');
    await expectLater(
      DeviceSnapshotFile().open(),
      throwsA(
        isA<FormatException>().having(
          (failure) => failure,
          'failure',
          isNot(isA<NewerSnapshot>()),
        ),
      ),
    );
  });
}
