import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/push/domain/push_device_repository.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';

/// Registers this install's push token with the server once the person is signed in, and again when the token or the
/// language changes. A refusal is not shown: alerts still reach the inbox, and the next sign-in tries again.
class PushRegistrar {
  new(this._messaging, this._devices);

  final PushMessaging _messaging;
  final PushDeviceRepository _devices;

  /// How long the phone is given to hand over its token, so one that never answers does not hold up the registrations
  /// that wait behind it.
  static const _tokenWait = Duration(seconds: 30);

  /// The registration under way. The next one waits for it, so the server is left with the latest token and language
  /// and not with whichever call happened to arrive last.
  Future<void> _last = Future<void>.value();

  /// Whether the server now has this install's token; false when the phone gave none or the server refused it.
  Future<bool> register() {
    final registration = _last.then((_) => _register());
    _last = registration.then((_) {}, onError: (Object _) {});
    return registration;
  }

  Future<bool> _register() async {
    // `then` types the future as one that may hold nothing, which `onTimeout` needs whatever the driver returned.
    final token = await _messaging.token().then<String?>((token) => token).timeout(_tokenWait, onTimeout: () => null);
    if (token == null || token.isEmpty) return false;
    try {
      await _devices.register(token);
      return true;
    } on ApiFailure {
      return false;
    }
  }
}
