import 'package:bravynix_school_erp/core/network/network_status.dart';

/// A phone whose network a test turns off and on.
class FakeNetworkStatus implements NetworkStatus {
  new({this.isOnline = true});

  bool isOnline;

  @override
  Future<bool> get online async => isOnline;
}
