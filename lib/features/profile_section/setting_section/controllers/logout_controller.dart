import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LogoutController extends GetxController {
  final RxBool _isLoggingOut = false.obs;

  bool get isLoggingOut => _isLoggingOut.value;

  Future<void> logout() async {
    _isLoggingOut.value = true;

    try {
      // Simulate logout process
      await Future.delayed(const Duration(seconds: 1));

      // Show success message
      Get.snackbar(
        'Logged Out',
        'You have been successfully logged out.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Close the popup
      Get.back();

      // Here you would typically:
      // - Clear user session
      // - Clear stored data
      // - Navigate to login screen
      // - Reset app state
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to logout. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoggingOut.value = false;
    }
  }

  void cancelLogout() {
    Get.back();
  }
}
