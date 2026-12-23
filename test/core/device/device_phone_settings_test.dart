import 'package:bravynix_school_erp/core/device/device_phone_settings.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeLauncher extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  final urls = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    urls.add(url);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.bravynix.schoolerp/settings');
  final calls = <String>[];
  late _FakeLauncher launcher;

  setUp(() {
    calls.clear();
    UrlLauncherPlatform.instance = launcher = _FakeLauncher();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test("Android opens the app's page over the channel", () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(PhoneSettings.available, isTrue);
    await const DevicePhoneSettings().open();
    expect(calls, ['open']);
    expect(launcher.urls, isEmpty);
  });

  test("iOS opens the app's page by its link", () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(PhoneSettings.available, isTrue);
    await const DevicePhoneSettings().open();
    expect(launcher.urls, ['app-settings:']);
    expect(calls, isEmpty);
  });

  test('a computer has no such page, and nothing is asked of it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(PhoneSettings.available, isFalse);
    await const DevicePhoneSettings().open();
    expect(calls, isEmpty);
    expect(launcher.urls, isEmpty);
  });
}
