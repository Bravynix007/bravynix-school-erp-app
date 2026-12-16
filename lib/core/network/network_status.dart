import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// Whether the phone has a network to send a call on. It cannot promise the server answers (a Wi-Fi with no internet
/// still counts), so a call that goes out can still fail as a network error; it only spares the wait when there is
/// plainly nothing to send on.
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
      // The phone could not say: the call is sent, and fails on its own if there is no network.
      return true;
    } on MissingPluginException {
      return true;
    }
  }
}
