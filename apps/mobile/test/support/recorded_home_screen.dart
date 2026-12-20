import 'package:application/application.dart';

/// A home screen widget that keeps what it was given, for the test to read.
class RecordedHomeScreen implements HomeScreenWidget {
  /// The list shown last.
  HomeScreenList? list;

  /// The title shown last.
  String? get title => list?.title;

  /// How the microphone was named.
  String? speak;

  void Function()? _onDictate;

  @override
  Future<void> show(HomeScreenList list) async => this.list = list;

  /// The ids of what was ticked on the widget, not yet taken by the app.
  final List<String> ticked = <String>[];

  @override
  Future<List<String>> takeTicked() async {
    final taken = [...ticked];
    ticked.clear();
    return taken;
  }

  @override
  Future<void> forgetTicked(List<String> ids) async =>
      ticked.removeWhere(ids.contains);

  void Function(String id)? _onOpened;

  @override
  void onItemOpened(void Function(String id) opened) => _onOpened = opened;

  /// Taps the menu of the item [id] on the widget.
  void open(String id) => _onOpened!(id);

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    speak = title;
    _onDictate = onDictate;
  }

  /// Taps the widget's microphone.
  void dictate() => _onDictate!();
}
