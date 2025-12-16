import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/profile_section/common_model/profile_model.dart';
import 'package:sovangels/features/profile_section/common_model/profile_service.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/notification_controller.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class ProfileController extends GetxController {
  final notificationController = Get.put(NotificationController());

  // Observable profile data
  final Rx<ProfileModel?> profile = Rx<ProfileModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxInt selectedTab = 0.obs;
  late final PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: selectedTab.value);
  }

  // ------------------------- Dependency Injection-------------------------------
  final ProfileRepo profileRepo = ProfileRepo();
  final UserPreferences prefs = UserPreferences();

  // ------------------------- Helper Functions-------------------------------

  void changeTab(int index, {bool fromPage = false}) {
    selectedTab.value = index;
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

  // ------------------------- Static Functions-------------------------------
  Future<void> verifyId() async {
    profile.value = profile.value?.copyWith(isVerified: true);
    if (profile.value == null) {
      // log error
      log('Profile not loaded');
      return;
    }
    isUpdating.value = true;
    try {
      final success = await ProfileService.verifyId(profile.value!.id);

      if (success) {
        profile.value = profile.value!.copyWith(isVerified: true);
        Fluttertoast.showToast(msg: 'ID verification completed!');
      }
    } catch (e) {
      // log error
      log(e.toString());
    } finally {
      isUpdating.value = false;
    }
  }

  // ------------------------- API Calls-------------------------------
  // for delete account
  Future<void> deleteAccount(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final response = await profileRepo.deleteAccount();
      if (response["status"] == true) {
        prefs.removeIsLoggedIn();
        Get.deleteAll();
        await prefs.setIsLoggedIn(false);
        await prefs.clearAll();
        Fluttertoast.showToast(
          msg: response["message"] ?? 'Account deleted successfully!.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        if (context.mounted) {
          context.go(AppConstants.signupRoute);
        }
      }
    } catch (e) {
      // log error
      log(e.toString());
      Fluttertoast.showToast(
        msg: e.toString().replaceAll("Error During Communication", "").trim(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      context.loaderOverlay.hide();
    }
  }
}
