import 'package:application/application.dart';

/// A home screen widget that keeps what it was given, for the test to read.
class RecordedHomeScreen implements HomeScreenWidget {
  /// The title shown last.
  String? title;

  /// The lines shown last.
  List<String>? lines;

  /// How the microphone was named.
  String? speak;

  void Function()? _onDictate;

  @override
  Future<void> show(String title, List<String> lines) async {
    this.title = title;
    this.lines = lines;
  }

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    speak = title;
    _onDictate = onDictate;
  }

  /// Taps the widget's microphone.
  void dictate() => _onDictate!();
}
