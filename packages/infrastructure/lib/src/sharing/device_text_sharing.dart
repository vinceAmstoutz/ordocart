import 'package:application/application.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the device's share sheet, through the share_plus plugin.
class DeviceTextSharing implements TextSharing {
  @override
  Future<void> share(String text) =>
      SharePlus.instance.share(ShareParams(text: text));
}
