import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

/// The device's share sheet, keeping what it was handed.
class _RecordingSharePlatform extends SharePlatform
    with MockPlatformInterfaceMixin {
  final List<ShareParams> shared = <ShareParams>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params);
    return const ShareResult('', ShareResultStatus.success);
  }
}

void main() {
  test('hands the text to the share sheet of the device', () async {
    final platform = _RecordingSharePlatform();
    SharePlatform.instance = platform;

    await DeviceTextSharing().share('Dec 2026\n- Milk');

    expect(platform.shared.single.text, 'Dec 2026\n- Milk');
  });
}
