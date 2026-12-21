import 'dart:async';
import 'dart:convert';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

/// The device side of the speech plugin, scripted by each test.
class _FakeSpeechPlatform extends SpeechToTextPlatform
    with MockPlatformInterfaceMixin {
  bool available = true;

  /// False when the shopper has not let the app use the microphone.
  bool allowed = true;

  @override
  Future<bool> hasPermission() async => allowed;

  /// False when the device is still busy and silently refuses to start.
  bool starts = true;

  /// True when the device opens its microphone and then says nothing more.
  bool hangs = false;

  /// True when the device says it is done before it sends what it heard, as
  /// Android does when stopped, or when its end-of-speech timer runs out
  /// before the recogniser answers.
  bool doneFirst = false;
  String? heard;
  String? failure;
  String? listenedIn;

  /// Whether the last listen asked to recognise speech on the phone itself.
  bool? onTheDevice;
  bool stopped = false;

  @override
  Future<void> stop() async => stopped = true;

  @override
  Future<bool> initialize({
    Object? debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async => available;

  @override
  Future<bool> listen({
    String? localeId,
    Object? partialResults = true,
    Object? onDevice = false,
    int listenMode = 0,
    Object? sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    listenedIn = options?.localeId ?? localeId;
    onTheDevice = options?.onDevice as bool?;
    if (!starts) return false;
    unawaited(
      Future<void>.microtask(() {
        // As the device does once its microphone is open.
        onStatus?.call('listening');
        if (hangs) return;
        if (failure case final String error) {
          onError?.call(
            jsonEncode(<String, Object>{'errorMsg': error, 'permanent': true}),
          );
          return;
        }
        if (heard == null || doneFirst) {
          onStatus?.call('notListening');
          onStatus?.call('doneNoResult');
        }
        if (heard == null) return;
        if (doneFirst) {
          // What was heard comes a moment later.
          unawaited(
            Future<void>.delayed(const Duration(milliseconds: 10), hear),
          );
          return;
        }
        hear();
      }),
    );
    return true;
  }

  void hear() => onTextRecognition?.call(
    jsonEncode(<String, Object>{
      'alternates': <Object>[
        <String, Object>{'recognizedWords': heard!, 'confidence': 0.9},
      ],
      'resultType': 2,
    }),
  );
}

void main() {
  late _FakeSpeechPlatform platform;
  late DeviceSpeechRecognizer recognizer;

  setUp(() {
    platform = _FakeSpeechPlatform();
    SpeechToTextPlatform.instance = platform;
    recognizer = DeviceSpeechRecognizer(
      speech: SpeechToText.withMethodChannel(),
      startGrace: const Duration(milliseconds: 50),
      stopGrace: const Duration(milliseconds: 50),
    );
  });

  group('DeviceSpeechRecognizer', () {
    test('hears what the shopper said', () async {
      platform.heard = 'two litres of milk';

      expect(
        await recognizer.listen(SpokenLocale.englishUs),
        'two litres of milk',
      );
    });

    test('keeps what was said when the device says it is done first', () async {
      platform
        ..heard = 'milk'
        ..doneFirst = true;

      expect(await recognizer.listen(SpokenLocale.englishUs), 'milk');
    });

    test('listens through the device plugin by default', () async {
      platform.heard = 'milk';

      expect(
        await DeviceSpeechRecognizer().listen(SpokenLocale.englishUs),
        'milk',
      );
    });

    test('says speech cannot be recognised on a phone without it', () async {
      platform.available = false;

      await expectLater(
        recognizer.listen(SpokenLocale.englishUs),
        throwsA(
          isA<MicrophoneUnavailable>().having(
            (unavailable) => unavailable.trouble,
            'trouble',
            MicrophoneTrouble.unavailable,
          ),
        ),
      );
    });

    test('says the microphone is not allowed when it is not', () async {
      platform
        ..available = false
        ..allowed = false;

      await expectLater(
        recognizer.listen(SpokenLocale.englishUs),
        throwsA(
          isA<MicrophoneUnavailable>().having(
            (unavailable) => unavailable.trouble,
            'trouble',
            MicrophoneTrouble.denied,
          ),
        ),
      );
    });

    test('listens in the language the shopper speaks', () async {
      platform.heard = 'du lait';

      await recognizer.listen(SpokenLocale.frenchFrance);

      expect(platform.listenedIn, 'fr_FR');
    });

    test('recognises speech on the phone itself', () async {
      platform.heard = 'milk';

      await recognizer.listen(SpokenLocale.englishUs);

      expect(platform.onTheDevice, isTrue);
    });

    test('listens in the regional variant asked for', () async {
      platform.heard = 'milk';

      await recognizer.listen(SpokenLocale.englishUk);

      expect(platform.listenedIn, 'en_GB');
    });

    test('hears nothing when the shopper stays silent', () async {
      expect(
        await recognizer
            .listen(SpokenLocale.englishUs)
            .timeout(const Duration(seconds: 1)),
        isNull,
      );
    });

    test('stops waiting when the recogniser fails', () async {
      platform.failure = 'error_no_match';

      expect(
        await recognizer
            .listen(SpokenLocale.frenchFrance)
            .timeout(const Duration(seconds: 1)),
        isNull,
      );
    });

    for (final (error, trouble) in [
      ('error_permission', MicrophoneTrouble.denied),
      ('error_language_unavailable', MicrophoneTrouble.unavailable),
      ('error_language_not_supported', MicrophoneTrouble.unavailable),
      ('error_network', MicrophoneTrouble.failed),
    ]) {
      test('says why it failed when the recogniser says $error', () async {
        platform.failure = error;

        await expectLater(
          recognizer
              .listen(SpokenLocale.frenchFrance)
              .timeout(const Duration(seconds: 1)),
          throwsA(
            isA<MicrophoneUnavailable>().having(
              (unavailable) => unavailable.trouble,
              'trouble',
              trouble,
            ),
          ),
        );
      });
    }

    for (final error in ['error_speech_timeout', 'error_client']) {
      test('hears nothing when the recogniser says $error', () async {
        platform.failure = error;

        expect(
          await recognizer
              .listen(SpokenLocale.frenchFrance)
              .timeout(const Duration(seconds: 1)),
          isNull,
        );
      });
    }

    test('stops waiting when the device never starts listening', () async {
      platform.starts = false;

      expect(
        await recognizer
            .listen(SpokenLocale.englishUs)
            .timeout(const Duration(seconds: 1)),
        isNull,
      );
    });

    test(
      'stops waiting once stopped, even if the device says nothing',
      () async {
        platform.hangs = true;
        final heard = recognizer.listen(SpokenLocale.englishUs);
        await pumpEventQueue();

        await recognizer.stop();

        expect(await heard.timeout(const Duration(seconds: 1)), isNull);
      },
    );

    test('ends a listen still waiting when another starts', () async {
      platform.hangs = true;
      final first = recognizer.listen(SpokenLocale.englishUs);
      await pumpEventQueue();

      unawaited(recognizer.listen(SpokenLocale.englishUs));

      expect(await first.timeout(const Duration(seconds: 1)), isNull);
    });

    test('keeps a new listen open when the one before gives up', () {
      fakeAsync((time) {
        platform.starts = false;
        unawaited(recognizer.listen(SpokenLocale.englishUs));
        time.elapse(const Duration(milliseconds: 30));
        var ended = false;
        unawaited(
          recognizer.listen(SpokenLocale.englishUs).then((_) => ended = true),
        );

        time.elapse(const Duration(milliseconds: 30));

        expect(ended, isFalse);
      });
    });

    test('keeps a new listen open when the one before was stopped', () {
      fakeAsync((time) {
        platform.hangs = true;
        unawaited(recognizer.listen(SpokenLocale.englishUs));
        time.flushMicrotasks();
        unawaited(recognizer.stop());
        time.elapse(const Duration(milliseconds: 10));
        var ended = false;
        unawaited(
          recognizer.listen(SpokenLocale.englishUs).then((_) => ended = true),
        );

        time.elapse(const Duration(milliseconds: 60));

        expect(ended, isFalse);
      });
    });

    test('stops listening when the shopper is done', () async {
      platform.heard = 'milk';
      await recognizer.listen(SpokenLocale.englishUs);

      await recognizer.stop();

      expect(platform.stopped, isTrue);
    });
  });
}
