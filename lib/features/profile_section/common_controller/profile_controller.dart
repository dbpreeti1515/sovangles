import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/authentication/models/start_verrif_session.dart';

import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/notification_controller.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class ProfileController extends GetxController {
  final notificationController = Get.put(NotificationController());

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxInt selectedTab = 0.obs;
  RxBool isUserVerified = false.obs;

  late final PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: selectedTab.value);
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

  // verrif verification logic
  Future<void> startVerificationFlow(BuildContext context) async {
    try {
      context.loaderOverlay.show();

      final response = await profileRepo.startVeriffSession();
      final value = CreateSessionModel.fromJson(response);

      if (value.success == true && value.verificationUrl != null) {
        final sessionUrl = value.verificationUrl!;
        log('************************** $sessionUrl');
        log('************************** $response');

        context.loaderOverlay.hide();

        // Open WebView
        final result = await context.push(
          AppConstants.veriffWebViewRoute,
          extra: {"sessionUrl": sessionUrl},
        );

        if (result == true) {
          log("✅ WebView closed, start polling...");
          if (isUserVerified.value == true) {
            if (context.mounted) {
              Fluttertoast.showToast(
                msg: "Verification completed successfully",
              );
              Future.delayed(const Duration(seconds: 2), () {
                context.pop();
              });
            }
          } else {
            Fluttertoast.showToast(
              msg: "Verification Failed/Rejected , Please try again",
            );
          }
        } else {
          log("❌ Verification WebView cancelled or failed");
        }
      } else {
        context.loaderOverlay.hide();
      }
    } catch (e, s) {
      context.loaderOverlay.hide();
      log("❌ Error: $e $s");
    }
  }

  // Logout
  Future<void> logout(BuildContext context) async {
    context.loaderOverlay.show();
    bool logoutSuccessToastShown = false;
    String deviceToken = await prefs.getToken() ?? '';
    try {
      final body = {"deviceToken": deviceToken};

      final response = await profileRepo.logout(body);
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
        msg: AppStrings.sessionExpired(context),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      logoutSuccessToastShown = true;
    }
    if (!logoutSuccessToastShown) {
      Fluttertoast.showToast(
        msg: AppStrings.logoutSuccess(context),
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
    context.go(AppConstants.loginRoute);
    context.loaderOverlay.hide();
  }

  // Delete account
  Future<void> deleteAccount(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final response = await profileRepo.deleteAccount();
      if (response["status"] == true) {
        Get.deleteAll();
        await prefs.clearAll();
        prefs.removeIsLoggedIn();
        prefs.removeToken();
        prefs.removeUserData();
        await prefs.setIsFirstTime(true);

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
