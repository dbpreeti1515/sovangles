import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';

class ChatScreenController extends GetxController {
  // -----------------------Controllers----------------------
  final AlertController alertController = Get.put(AlertController());

  // -----------------------Variables----------------------
  final RxInt _selectedTab = 0.obs;
  late final PageController pageController;

  // -----------------------Getters----------------------
  int get selectedTab => _selectedTab.value;

  @override
  void onInit() {
    super.onInit();
    // Initialize PageController with current selectedTab value
    pageController = PageController(initialPage: _selectedTab.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  // -----------------------Methods----------------------
  // Change tab and animate page view unless change came from page swipe.
  void changeTab(int index, {bool fromPage = false}) {
    _selectedTab.value = index;
    if (!fromPage) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    changeTab(index, fromPage: true);
  }
}
