import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';

class BottomBarController extends GetxController {
  final RxInt _currentIndex = 0.obs;

  int get currentIndex => _currentIndex.value;

  @visibleForTesting
  bool isReportsControllerRegistered() => Get.isRegistered<ReportsController>();

  @visibleForTesting
  ReportsController findReportsController() => Get.find<ReportsController>();

  void changeTab(int index) {
    if (index < 0 || index > 4) return;

    // 🔥 If user is leaving Reports tab (actual index = 3)
    if (_currentIndex.value == 3 && index != 3) {
      log('clearing reports controller');
      if (isReportsControllerRegistered()) {
        findReportsController().clearControllers();
      }
    }

    _currentIndex.value = index;
  }

  bool isTabSelected(int index) {
    return _currentIndex.value == index;
  }
}
