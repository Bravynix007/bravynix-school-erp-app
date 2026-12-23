import 'package:bravynix_school_erp/core/device/phone_settings.dart';

/// The phone's settings, counting how often the app's page was asked for.
class FakePhoneSettings implements PhoneSettings {
  int opened = 0;

  @override
  Future<void> open() async => opened++;
}
