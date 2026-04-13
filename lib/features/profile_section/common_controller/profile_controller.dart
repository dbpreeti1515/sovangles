// ignore_for_file: use_build_context_synchronously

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
  late final UserPreferences prefs;
  late final ProfileRepo profileRepo;

  ProfileController({UserPreferences? prefs, ProfileRepo? profileRepo}) {
    this.prefs = prefs ?? UserPreferences();
    this.profileRepo = profileRepo ?? ProfileRepo();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  @visibleForTesting
  void showLoader(BuildContext context) {
    context.loaderOverlay.show();
  }

  @visibleForTesting
  void hideLoader(BuildContext context) {
    context.loaderOverlay.hide();
  }

  @visibleForTesting
  Future<dynamic> pushRoute(
    BuildContext context,
    String route, {
    Object? extra,
  }) {
    return context.push(route, extra: extra);
  }

  @visibleForTesting
  void goRoute(BuildContext context, String route) {
    context.go(route);
  }

  @visibleForTesting
  void animatePage(int index) {
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  // ------------------------- Helper Functions-------------------------------

  // Change tab and animate page view unless change came from page swipe.
  void changeTab(int index, {bool fromPage = false}) {
    selectedTab.value = index;
    if (!fromPage) {
      animatePage(index);
    }
  }

  void onPageChanged(int index) {
    changeTab(index, fromPage: true);
  }

  // verrif verification logic
  Future<void> startVerificationFlow(BuildContext context) async {
    try {
      showLoader(context);

      final response = await profileRepo.startVeriffSession();
      final value = CreateSessionModel.fromJson(response);

      if (value.success == true && value.verificationUrl != null) {
        final sessionUrl = value.verificationUrl!;
        log('************************** $sessionUrl');
        log('************************** $response');

        if (context.mounted) {
          hideLoader(context);
        }

        // Open WebView
        final result = await pushRoute(
          context,
          AppConstants.veriffWebViewRoute,
          extra: {"sessionUrl": sessionUrl},
        );

        if (result == true) {
          log("✅ WebView closed, start polling...");
          if (isUserVerified.value == true) {
            if (context.mounted) {
              showToast("Verification completed successfully");
              Future.delayed(const Duration(seconds: 2), () {
                context.pop();
              });
            }
          } else {
            showToast("Verification Failed/Rejected , Please try again");
          }
        } else {
          log("❌ Verification WebView cancelled or failed");
        }
      } else {
        if (context.mounted) {
          hideLoader(context);
        }
      }
    } catch (e, s) {
      if (context.mounted) {
        hideLoader(context);
      }
      log("❌ Error: $e $s");
    }
  }

  // For Update Veriff Status
  Future<void> updateVeriffStatus(BuildContext context) async {
    try {
      final response = await profileRepo.updateStatus();
      if (response["status"] == true) {
        showToast(response["message"] ?? 'Verification completed successfully');
      }
    } catch (e) {
      log("❌ Error: $e");
      showToast(
        e.toString().replaceAll("Error During Communication", "").trim(),
      );
    }
  }

  // Logout
  Future<void> logout(BuildContext context) async {
    showLoader(context);
    bool logoutSuccessToastShown = false;
    String deviceToken = await prefs.getToken() ?? '';
    try {
      final body = {"deviceToken": deviceToken};

      final response = await profileRepo.logout(body);

      if (response['status'] == true) {
        showToast(response['message'] ?? 'Logout successfully!');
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
    await cleardata();
    Get.deleteAll();
    goRoute(context, AppConstants.loginRoute);
    if (context.mounted) {
      hideLoader(context);
    }
  }

  // Delete account
  Future<void> deleteAccount(BuildContext context) async {
    try {
      showLoader(context);
      final response = await profileRepo.deleteAccount();
      if (response["status"] == true) {
        Get.deleteAll();
        await cleardata();

        showToast(response["message"] ?? 'Account deleted successfully!.');
        if (context.mounted) {
          goRoute(context, AppConstants.signupRoute);
        }
      }
    } catch (e) {
      // log error
      log(e.toString());
      showToast(
        e.toString().replaceAll("Error During Communication", "").trim(),
      );
    } finally {
      if (context.mounted) {
        hideLoader(context);
      }
    }
  }

  Future<void> cleardata() async {
    await prefs.clearAll();
    prefs.removeIsLoggedIn();
    prefs.removeToken();
    prefs.removeUserData();
    await prefs.setIsFirstTime(true);
  }
}
