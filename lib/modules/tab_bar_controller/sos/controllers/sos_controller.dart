import 'package:get/get.dart';

class SosController extends GetxController {
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;

  // Observable variable for emergency count
  final RxInt _emergencyCount = 0.obs;

  // Getters
  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;

  // Method to send SOS alert
  void sendSosAlert() {
    _isSosActive.value = true;
    _emergencyCount.value++;

    // Show success message
    Get.snackbar(
      'SOS Alert',
      'Emergency alert has been sent!',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );

    // Reset SOS state after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      _isSosActive.value = false;
    });
  }

  // Method to reset emergency count
  void resetEmergencyCount() {
    _emergencyCount.value = 0;
  }

  // Method to get emergency status
  String get emergencyStatus {
    if (_isSosActive.value) {
      return 'Emergency Active';
    } else if (_emergencyCount.value > 0) {
      return 'Emergency Sent: $_emergencyCount';
    } else {
      return 'Ready';
    }
  }
}
