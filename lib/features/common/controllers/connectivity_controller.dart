import 'dart:async';
import 'package:get/get.dart';
import 'package:sovangels/utils/services/connectivity_service.dart';

class ConnectivityController extends GetxController {
  final ConnectivityService _connectivityService = ConnectivityService();
  final RxBool isConnected = true.obs;
  StreamSubscription<bool>? _connectivitySubscription;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    // Check initial connectivity
    final initialStatus = await _connectivityService.checkConnectivity();
    isConnected.value = initialStatus;

    // Listen to connectivity changes
    _connectivitySubscription = _connectivityService.connectionStream.listen((
      connected,
    ) {
      isConnected.value = connected;
    });
  }

  Future<bool> checkInternet() async {
    final status = await _connectivityService.checkConnectivity();
    isConnected.value = status;
    return status;
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    _connectivityService.dispose();
    super.onClose();
  }
}
