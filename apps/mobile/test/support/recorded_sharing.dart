import 'package:application/application.dart';

/// A share sheet that keeps what it was handed instead of showing it.
class RecordedSharing implements TextSharing {
  /// Every text shared, in order.
  final List<String> shared = <String>[];

  @override
  Future<void> share(String text) async => shared.add(text);
}
