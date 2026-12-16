import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// Whether the phone says it has a network. It is a guess either way (a Wi-Fi with no internet counts as one, and some
/// VPNs and phones report none when there is one), so it is only asked why a call got no answer, never whether to send
/// one.
abstract interface class NetworkStatus {
  /// False only when the phone has no Wi-Fi, mobile data, Ethernet or VPN at all.
  Future<bool> get online;
}

/// The phone's own answer, from `connectivity_plus`.
class DeviceNetworkStatus implements NetworkStatus {
  new([Connectivity? connectivity]) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get online async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } on PlatformException {
      // The phone could not say: the failure keeps its own words.
      return true;
    } on MissingPluginException {
      return true;
    }
  }
}
