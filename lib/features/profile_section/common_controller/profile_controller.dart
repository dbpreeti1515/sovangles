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
    // Initialize PageController with current selectedTab value
    pageController = PageController(initialPage: selectedTab.value);
    refreshProfile();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  // ***********************Dependency Injection**************************
  final UserPreferences prefs = UserPreferences();
  final ProfileRepo profileRepo = ProfileRepo();

  // ------------------------- Helper Functions-------------------------------

  // Change tab and animate page view unless change came from page swipe.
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

  // Load profile data
  Future<void> _loadProfile() async {
    isLoading.value = true;

    try {
      final profile = await ProfileService.fetchProfile('1');
      this.profile.value = profile;
    } catch (e) {
      // log error
      log('Failed to load profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Update profile information
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? bio,
  }) async {
    if (profile.value == null) {
      // log error
      log('Profile not loaded');
      return;
    }

    isUpdating.value = true;

    try {
      final updatedProfile = profile.value!.copyWith(
        name: name,
        email: email,
        phone: phone,
        bio: bio,
      );

      await ProfileService.updateProfile(updatedProfile);
      profile.value = updatedProfile;
      // log success
      log('Profile updated successfully');
    } catch (e) {
      // log error
      log(e.toString());
    } finally {
      isUpdating.value = false;
    }
  }

  // Verify ID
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

  // Refresh profile data
  Future<void> refreshProfile() async {
    await _loadProfile();
  }

  // Logout
  Future<void> logout(BuildContext context) async {
    // try {
    //   final response = await profileRepo.logout();
    //   if (response["status"] == true) {
    //     Get.deleteAll();
    //     await UserPreferences().clearAll();
    //     UserPreferences().removeIsLoggedIn();
    //     UserPreferences().removeToken();
    //     UserPreferences().removeUserData();
    //     Fluttertoast.showToast(
    //       msg: response["message"] ?? 'Logout successfully!',
    //     );
    //     context.go(AppConstants.signupRoute);
    //   }
    // } catch (e) {
    //   // log error
    //   log(e.toString());
    // }
     context.loaderOverlay.show();
    bool logoutSuccessToastShown = false;
    try {
      final response = await profileRepo.logout();
      if (response['status'] == true) {
        Fluttertoast.showToast(
          msg: response['message'] ?? 'Logout successfully!',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        logoutSuccessToastShown = true;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Session expired. Logging out...",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      logoutSuccessToastShown = true;
    }
    if (!logoutSuccessToastShown) {
      Fluttertoast.showToast(
        msg: "Logout successfully!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
    await prefs.clearAll();
    prefs.removeIsLoggedIn();
    prefs.removeToken();
    prefs.removeUserData();
    await prefs.setIsFirstTime(true);
    Get.deleteAll();
    context.go(AppConstants.signupRoute);
    context.loaderOverlay.hide();
  }

  // Delete account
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
