import 'dart:convert';

import 'package:application/application.dart';
import 'package:home_widget/home_widget.dart';

/// The list widget on the device's home screen, through the home_widget
/// plugin; the drawing itself is the app's Android widget provider's.
class DeviceHomeScreenWidget implements HomeScreenWidget {
  /// The Android widget provider that draws the list.
  static const _provider = 'tech.vinceamstoutz.ordocart.ListWidget';

  /// Where the microphone's link leads: ordocart://dictate.
  static const _dictate = 'dictate';

  @override
  Future<void> show(HomeScreenList list) async {
    await HomeWidget.saveWidgetData<String>('title', list.title);
    await HomeWidget.saveWidgetData<String>(
      'items',
      jsonEncode([
        for (final item in list.items)
          {
            'id': item.id,
            'text': item.text,
            'tick': item.tick,
            'menu': item.menu,
          },
      ]),
    );
    await HomeWidget.saveWidgetData<String>('empty', list.empty);
    await HomeWidget.saveWidgetData<String>('emptyHint', list.emptyHint);
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
  }

  /// The ids of the boxes ticked on the widget, kept by its provider as a
  /// JSON list until the app takes them.
  static const _ticked = 'ticked';

  @override
  Future<List<String>> takeTicked() async {
    final ticked = await HomeWidget.getWidgetData<String>(_ticked);
    if (ticked == null) return <String>[];
    await HomeWidget.saveWidgetData<String>(_ticked, null);
    return (jsonDecode(ticked) as List<Object?>).cast<String>();
  }

  @override
  Future<void> forgetTicked(List<String> ids) async {
    // Read again: a box may have been ticked since the app took the others.
    final ticked = await HomeWidget.getWidgetData<String>(_ticked);
    final left = (jsonDecode(ticked ?? '[]') as List<Object?>).cast<String>()
      ..removeWhere(ids.contains);
    await HomeWidget.saveWidgetData<String>(
      _ticked,
      left.isEmpty ? null : jsonEncode(left),
    );
  }

  /// Where an item's menu leads: `ordocart://item/<id>`.
  static const _item = 'item';

  /// What a tap on an item's menu does, as last asked.
  void Function(String id)? _onOpened;

  @override
  void onItemOpened(void Function(String id) opened) {
    final listening = _onOpened != null;
    _onOpened = opened;
    // Listened to once, for as long as the app runs.
    if (listening) return;
    HomeWidget.launches<String>(
      (uri) => uri.host == _item && uri.pathSegments.length == 1
          ? uri.pathSegments.single
          : null,
    ).listen((id) => _onOpened!(id));
  }

  /// What a tap on the microphone does, as last offered.
  void Function()? _onDictate;

  /// Whether the taps on the microphone are listened to: once, for as long
  /// as the app runs, however often dictation is offered again, such as when
  /// the language changes.
  var _listening = false;

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    // Read out by a screen reader; drawn at the widget's next redraw.
    await HomeWidget.saveWidgetData<String>('speak', title);
    _onDictate = onDictate;
    if (_listening) return;
    _listening = true;
    HomeWidget.launches<Uri>((uri) => uri.host == _dictate ? uri : null)
        .listen((_) => _onDictate!());
  }
}
