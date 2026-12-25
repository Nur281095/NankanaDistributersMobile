import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin wrapper around [Connectivity] for splash/bootstrap (Phase 1).
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// True when the device reports any non-none interface.
  ///
  /// Note: this does not guarantee the API is reachable — pair with
  /// [HealthApi.check] during bootstrap.
  Future<bool> hasNetworkInterface() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isEmpty) return false;
    return results.any((result) => result != ConnectivityResult.none);
  }

  Stream<List<ConnectivityResult>> get onChanges =>
      _connectivity.onConnectivityChanged;
}
