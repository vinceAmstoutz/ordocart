import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

SharedMediaFile _shared(String path, SharedMediaType type) =>
    SharedMediaFile(path: path, type: type);

/// The plugin, when what opened the app was a share it cannot read.
class _UnreadableShare extends ReceiveSharingIntent {
  @override
  Future<List<SharedMediaFile>> getInitialMedia() async => throw TypeError();

  @override
  Stream<List<SharedMediaFile>> getMediaStream() => const Stream.empty();

  @override
  Future<void> reset() async {}
}

void main() {
  late StreamController<List<SharedMediaFile>> later;

  void sharing({List<SharedMediaFile> toOpen = const []}) {
    // Broadcast, as the plugin's own stream is.
    later = StreamController<List<SharedMediaFile>>.broadcast();
    addTearDown(later.close);
    ReceiveSharingIntent.setMockValues(
      initialMedia: toOpen,
      mediaStream: later.stream,
    );
  }

  test('hands over the text shared to open the app', () async {
    sharing(toOpen: [_shared('milk', SharedMediaType.text)]);
    final texts = <String>[];

    DeviceSharedTexts().listen(texts.add);
    await pumpEventQueue();

    expect(texts, ['milk']);
  });

  test('hands over the text shared to open the app only once', () async {
    sharing(toOpen: [_shared('milk', SharedMediaType.text)]);
    final texts = <String>[];
    DeviceSharedTexts().listen(texts.add);
    await pumpEventQueue();

    DeviceSharedTexts().listen(texts.add);
    await pumpEventQueue();

    expect(texts, ['milk']);
  });

  test('hands over text shared while the app runs', () async {
    sharing();
    final texts = <String>[];
    DeviceSharedTexts().listen(texts.add);

    later.add([_shared('eggs', SharedMediaType.text)]);
    await pumpEventQueue();

    expect(texts, ['eggs']);
  });

  test('leaves out images and files', () async {
    sharing(toOpen: [_shared('/photo.jpg', SharedMediaType.image)]);
    final texts = <String>[];

    DeviceSharedTexts().listen(texts.add);
    await pumpEventQueue();

    expect(texts, isEmpty);
  });

  test('listens once, handing over to whoever asked last', () async {
    sharing();
    final first = <String>[];
    final last = <String>[];
    DeviceSharedTexts()
      ..listen(first.add)
      ..listen(last.add);

    later.add([_shared('eggs', SharedMediaType.text)]);
    await pumpEventQueue();

    expect(first, isEmpty);
    expect(last, ['eggs']);
  });

  test('goes on after a share it cannot read', () async {
    sharing();
    final texts = <String>[];
    DeviceSharedTexts().listen(texts.add);

    // What the plugin raises on a share with no plain text.
    later
      ..addError(TypeError())
      ..add([_shared('eggs', SharedMediaType.text)]);
    await pumpEventQueue();

    expect(texts, ['eggs']);
  });

  test('opens normally from a share it cannot read', () async {
    ReceiveSharingIntent.instance = _UnreadableShare();
    final texts = <String>[];

    DeviceSharedTexts().listen(texts.add);
    await pumpEventQueue();

    expect(texts, isEmpty);
  });
}
