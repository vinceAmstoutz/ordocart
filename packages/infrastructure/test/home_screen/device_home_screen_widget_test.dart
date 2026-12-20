import 'package:application/application.dart';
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
  // What the widget kept of the boxes ticked on it.
  String? ticked;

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
    ticked = null;
    HomeWidget.debugResetLaunches();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'initiallyLaunchedFromHomeWidget' => launchedWith,
            'getWidgetData' => ticked,
            _ => true,
          };
        });
  });

  const list = HomeScreenList(
    title: 'Dec 2026',
    items: <HomeScreenItem>[
      HomeScreenItem(
        id: 'm',
        text: 'Milk',
        tick: 'Tick off Milk',
        menu: 'More',
      ),
    ],
    empty: 'Nothing left',
    emptyHint: 'Tap the microphone',
  );

  test('hands the widget what to show, each item with its id', () async {
    await DeviceHomeScreenWidget().show(list);

    expect(
      calls
          .where((call) => call.method == 'saveWidgetData')
          .map((call) => call.arguments),
      <Object>[
        <String, Object?>{'id': 'title', 'data': 'Dec 2026'},
        <String, Object?>{
          'id': 'items',
          'data':
              '[{"id":"m","text":"Milk","tick":"Tick off Milk","menu":"More"}]',
        },
        <String, Object?>{'id': 'empty', 'data': 'Nothing left'},
        <String, Object?>{'id': 'emptyHint', 'data': 'Tap the microphone'},
      ],
    );
  });

  test('redraws the list widget once it holds what to show', () async {
    await DeviceHomeScreenWidget().show(list);

    expect(calls.last.method, 'updateWidget');
    expect(
      (calls.last.arguments as Map<Object?, Object?>)['qualifiedAndroidName'],
      'tech.vinceamstoutz.ordocart.ListWidget',
    );
  });

  test('hands over what was ticked on the widget, then forgets it', () async {
    ticked = '["m","e"]';

    final taken = await DeviceHomeScreenWidget().takeTicked();

    expect(taken, <String>['m', 'e']);
    expect(calls.last.arguments, <String, Object?>{
      'id': 'ticked',
      'data': null,
    });
  });

  test('forgets only the ticks it is told to, keeping any since', () async {
    ticked = '["m","e","x"]';

    await DeviceHomeScreenWidget().forgetTicked(<String>['m', 'e']);

    expect(calls.last.arguments, <String, Object?>{
      'id': 'ticked',
      'data': '["x"]',
    });
  });

  test('hands over nothing when nothing was ticked', () async {
    expect(await DeviceHomeScreenWidget().takeTicked(), isEmpty);
  });

  test('hands over the item whose menu opened the app', () async {
    launchedWith = 'ordocart://item/m%201';
    final opened = <String>[];

    DeviceHomeScreenWidget().onItemOpened(opened.add);
    await pumpEventQueue();

    expect(opened, <String>['m 1']);
  });

  test(
    'hands over the item whose menu is tapped while the app is open',
    () async {
      final widget = DeviceHomeScreenWidget();
      final before = <String>[];
      final after = <String>[];
      widget
        ..onItemOpened(before.add)
        ..onItemOpened(after.add);
      await pumpEventQueue();

      taps!.success('ordocart://item/m');
      taps!.success('ordocart://dictate');
      await pumpEventQueue();

      expect(before, isEmpty);
      expect(after, <String>['m']);
    },
  );

  test('ignores a link that is not an item menu', () async {
    launchedWith = 'ordocart://list/m';
    final opened = <String>[];

    DeviceHomeScreenWidget().onItemOpened(opened.add);
    await pumpEventQueue();

    expect(opened, isEmpty);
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
