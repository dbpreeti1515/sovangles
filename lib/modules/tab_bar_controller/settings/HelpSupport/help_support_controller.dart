import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HelpSupportController extends GetxController {
  final TextEditingController queryController = TextEditingController();
  final RxBool _isSubmitting = false.obs;

  bool get isSubmitting => _isSubmitting.value;

  Future<void> submitQuery() async {
    if (queryController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your query',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    _isSubmitting.value = true;

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      Get.snackbar(
        'Success',
        'Your query has been submitted successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear form
      queryController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit query. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isSubmitting.value = false;
    }
  }

  void openEmailSupport() {
    // In a real app, this would open the email client
    Get.snackbar(
      'Email Support',
      'support@sovangel.com',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    queryController.dispose();
    super.onClose();
  }
}
