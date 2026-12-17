import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real Roboto and Material Icons fonts shipped with the Flutter
/// SDK, and the app's own typeface, so screenshots show readable text
/// instead of placeholder boxes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fonts = Directory(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts',
  );
  await _load('Roboto', fonts, const [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]);
  await _load('MaterialIcons', fonts, const ['MaterialIcons-Regular.otf']);
  await _load('PlusJakartaSans', Directory('assets/fonts'), const [
    'PlusJakartaSans-Regular.ttf',
    'PlusJakartaSans-Medium.ttf',
    'PlusJakartaSans-SemiBold.ttf',
    'PlusJakartaSans-Bold.ttf',
    'PlusJakartaSans-ExtraBold.ttf',
  ]);
  // Phones show no keyboard focus ring.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  await testMain();
}

Future<void> _load(String family, Directory fonts, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('${fonts.path}/$file').readAsBytesSync();
    loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
