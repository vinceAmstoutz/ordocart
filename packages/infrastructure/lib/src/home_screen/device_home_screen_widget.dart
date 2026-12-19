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
  Future<void> show(String title, List<String> lines) async {
    await HomeWidget.saveWidgetData<String>('title', title);
    await HomeWidget.saveWidgetData<String>('lines', lines.join('\n'));
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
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
