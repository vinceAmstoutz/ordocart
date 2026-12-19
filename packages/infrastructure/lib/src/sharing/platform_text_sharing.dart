import 'package:application/application.dart';
import 'package:flutter/services.dart';

/// Opens Android's share sheet through the app's own platform channel, so
/// sharing needs no extra plugin and no permission.
class PlatformTextSharing implements TextSharing {
  /// Creates the adapter over [_channel].
  new([
    this._channel = const MethodChannel('tech.vinceamstoutz.ordocart/share'),
  ]);

  final MethodChannel _channel;

  @override
  Future<void> share(String text) => _channel.invokeMethod<void>('share', text);
}
