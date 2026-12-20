import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:ordocart/bootstrap/composition_root.dart';

void main() {
  test('runs on the phone microphone and clock', () async {
    // Never closed: the store opens on first use, which a test never makes.
    final root = CompositionRoot.onDevice();

    expect(root.speech, isA<DeviceSpeechRecognizer>());
    expect(root.clock, isA<SystemClock>());
    expect(root.file, isA<DeviceSnapshotFile>());
    expect(root.speaker, isA<DeviceSpeaker>());
  });
}
