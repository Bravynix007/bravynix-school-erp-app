import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// This app's page in the phone's settings, where a permission the person refused can be turned back on.
abstract interface class PhoneSettings {
  /// Whether this platform has such a page: Android and iOS.
  static bool get available =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Opens the page. Asking where there is none does nothing.
  Future<void> open();
}
