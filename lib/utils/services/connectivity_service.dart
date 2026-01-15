import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  bool _isConnected = true;

  ConnectivityService() {
    _init();
  }

  Future<void> _init() async {
    // Check initial connectivity
    await checkConnectivity();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((result) {
      _updateConnectionStatus(result);
    });
  }

  Future<bool> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return _updateConnectionStatus(result);
    } catch (e) {
      // If connectivity check fails, try to ping a reliable server
      return await _checkInternetAccess();
    }
  }

  bool _updateConnectionStatus(List<ConnectivityResult> result) {
    bool isConnected = result.any(
      (element) => element != ConnectivityResult.none,
    );

    // If connectivity says connected, verify with actual internet access
    if (isConnected) {
      _checkInternetAccess().then((hasInternet) {
        if (_isConnected != hasInternet) {
          _isConnected = hasInternet;
          _connectionController.add(_isConnected);
        }
      });
    } else {
      if (_isConnected != false) {
        _isConnected = false;
        _connectionController.add(_isConnected);
      }
    }

    return _isConnected;
  }

  Future<bool> _checkInternetAccess() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 5));
      bool hasInternet = result.isNotEmpty && result[0].rawAddress.isNotEmpty;

      if (_isConnected != hasInternet) {
        _isConnected = hasInternet;
        _connectionController.add(_isConnected);
      }

      return hasInternet;
    } catch (e) {
      if (_isConnected != false) {
        _isConnected = false;
        _connectionController.add(_isConnected);
      }
      return false;
    }
  }

  bool get isConnected => _isConnected;

  void dispose() {
    _connectionController.close();
  }
}
