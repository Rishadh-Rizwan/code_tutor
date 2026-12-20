import 'package:connectivity_plus/connectivity_plus.dart';

// Lightweight network check so sync flows can fall back to SQLite when offline.
class ConnectivityHelper {
  final Connectivity _connectivity;

  ConnectivityHelper({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
