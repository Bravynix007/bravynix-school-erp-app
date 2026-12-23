import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// The phone's own settings: iOS opens the app's page for the link `app-settings:`; on Android `MainActivity` opens it
/// over a method channel, since no link does.
class DevicePhoneSettings implements PhoneSettings {
  const new();

  static const _channel = MethodChannel('com.bravynix.schoolerp/settings');

  @override
  Future<void> open() async {
    if (!PhoneSettings.available) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await launchUrl(Uri.parse('app-settings:'));
    } else {
      await _channel.invokeMethod<void>('open');
    }
  }
}
