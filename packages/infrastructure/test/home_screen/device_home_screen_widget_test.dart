import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('home_widget');
  late List<MethodCall> calls;
  // Taps on the widget while the app runs, once the app listens for them.
  MockStreamHandlerEventSink? taps;
  String? launchedWith;

  setUpAll(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('home_widget/updates'),
          MockStreamHandler.inline(onListen: (_, events) => taps = events),
        ),
  );

  setUp(() {
    calls = <MethodCall>[];
    launchedWith = null;
    HomeWidget.debugResetLaunches();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'initiallyLaunchedFromHomeWidget'
              ? launchedWith
              : true;
        });
  });

  test('hands the widget the title and the lines to show', () async {
    await DeviceHomeScreenWidget().show('Dec 2026', <String>['Milk', 'Eggs']);

    expect(
      calls
          .where((call) => call.method == 'saveWidgetData')
          .map((call) => call.arguments),
      <Object>[
        <String, Object?>{'id': 'title', 'data': 'Dec 2026'},
        <String, Object?>{'id': 'lines', 'data': 'Milk\nEggs'},
      ],
    );
  });

  test('redraws the list widget once it holds what to show', () async {
    await DeviceHomeScreenWidget().show('Dec 2026', <String>['Milk']);

    expect(calls.last.method, 'updateWidget');
    expect(
      (calls.last.arguments as Map<Object?, Object?>)['qualifiedAndroidName'],
      'tech.vinceamstoutz.ordocart.ListWidget',
    );
  });

  test('calls back when its microphone opened the app', () async {
    launchedWith = 'ordocart://dictate';
    var dictated = 0;

    await DeviceHomeScreenWidget().offerDictation(
      'Add by voice',
      () => dictated++,
    );
    await pumpEventQueue();

    expect(dictated, 1);
  });

  test('names its microphone after the dictation it offers', () async {
    await DeviceHomeScreenWidget().offerDictation('Add by voice', () {});

    expect(
      calls.firstWhere((call) => call.method == 'saveWidgetData').arguments,
      <String, Object?>{'id': 'speak', 'data': 'Add by voice'},
    );
  });

  test('ignores a link that is not its microphone', () async {
    launchedWith = 'ordocart://list';
    var dictated = 0;

    await DeviceHomeScreenWidget().offerDictation(
      'Add by voice',
      () => dictated++,
    );
    await pumpEventQueue();

    expect(dictated, 0);
  });

  test(
    'calls back when its microphone is tapped while the app is open',
    () async {
      var dictated = 0;
      await DeviceHomeScreenWidget().offerDictation(
        'Add by voice',
        () => dictated++,
      );
      await pumpEventQueue();

      taps!.success('ordocart://dictate');
      await pumpEventQueue();

      expect(dictated, 1);
    },
  );

  test('calls back once per tap, as last offered', () async {
    final widget = DeviceHomeScreenWidget();
    var before = 0;
    var after = 0;
    await widget.offerDictation('Add by voice', () => before++);
    await widget.offerDictation('Diktieren', () => after++);
    await pumpEventQueue();

    taps!.success('ordocart://dictate');
    await pumpEventQueue();

    expect((before, after), (0, 1));
  });
}
