// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/models/verify_otp_model.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class VerifyOtpController extends GetxController {
  // ----------------------TextEditingControllers----------------------
  final TextEditingController otpController = TextEditingController();

  // ----------------------Repository----------------------
  late final AuthRepo authRepo;
  late final UserPreferences prefs;

  VerifyOtpController({AuthRepo? authRepo, UserPreferences? prefs}) {
    this.authRepo = authRepo ?? AuthRepo();
    this.prefs = prefs ?? UserPreferences();
  }

  // ----------------------Timer----------------------
  Timer? _timer;
  final RxInt countdown = 30.obs;
  static const int _initialCountdown = 30;

  // Getter to check if timer is active
  bool get isTimerActive => countdown.value > 0;

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }

  // Start the countdown timer
  void startTimer() {
    countdown.value = _initialCountdown;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown.value > 0) {
        countdown.value--;
      } else {
        timer.cancel();
      }
    });
  }

  // Stop the timer
  void stopTimer() {
    _timer?.cancel();
  }

  @visibleForTesting
  void showLoader(BuildContext context) {
    try {
      if (context.mounted) context.loaderOverlay.show();
    } catch (e) {
      // Ignore
    }
  }

  @visibleForTesting
  void hideLoader(BuildContext context) {
    try {
      if (context.mounted) context.loaderOverlay.hide();
    } catch (e) {
      // Ignore
    }
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  @visibleForTesting
  void showAppToast(String msg) {
    AppSnackBar.showToast(message: msg);
  }

  // ----------------------Api Call----------------------
  Future<void> verifyOtp(
    BuildContext context, {
    required String phoneNumber,
  }) async {
    try {
      showLoader(context);
      final body = {"phoneNo": phoneNumber, "otp": otpController.text};

      final response = await authRepo.verifyOtp(body);
      final model = VerifyOtpModel.fromJson(response);
      if (model.status == true) {
        prefs.setIsLoggedIn(true);
        await prefs.setToken(model.token);
        await prefs.setUserId(model.data.id);
        showToast(model.message);
        if (model.data.identityVerification?.status == 'approved') {
          context.go(AppConstants.locationAccesRoute);
        } else {
          context.push(AppConstants.verifyIdScreen, extra: "Auth_FLow");
        }
        otpController.clear();
      } else {
        showAppToast(model.message);
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      // Fluttertoast.showToast(
      //   msg: e.toString().replaceAll("Error during communication", ""),
      // );
    } finally {
      hideLoader(context);
    }
  }

  // *********************** Verify Forgot Password OTP **************************
  Future<void> verifyForgotPasswordOtp(
    BuildContext context, {
    required String phoneNumber,
  }) async {
    try {
      showLoader(context);
      final body = {"phoneNo": phoneNumber, "otp": otpController.text};

      final response = await authRepo.verifyForgotPasswordOtp(body);
      final model = VerifyOtpModel.fromJson(response);
      if (model.status == true) {
      final extra = {
        "phoneNumber": phoneNumber,
      };
        context.go(AppConstants.createPasswordRoute, extra: extra);
        showToast(model.message);
        otpController.clear();
      } else {
        showAppToast(model.message);
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      // Fluttertoast.showToast(
      //   msg: e.toString().replaceAll("Error during communication", ""),
      // );

    } finally {
      hideLoader(context);
    }
  }

  // verify New Phone Number
  Future<void> verifyNewNumber(
    BuildContext context, {
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      showLoader(context);
      final body = {"phoneNumber": phoneNumber, "otp": otp};
      final response = await authRepo.verifyNewNumber(body);
      final model = VerifyOtpModel.fromJson(response);
      if (model.status == true) {
        showAppToast(model.message);
        context.pop();
      } else {
        showAppToast(model.message);
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      // Fluttertoast.showToast(
      //   msg: e.toString().replaceAll("Error during communication", ""),
      // );
    } finally {
      hideLoader(context);
    }
  }

  // For resend otp
  Future<void> resendOtp(
    BuildContext context, {
    required String phoneNumber,
  }) async {
    // Check if timer is still active
    if (isTimerActive) {
      showAppToast("Please wait");
      return;
    }

    try {
      showLoader(context);
      final body = {"phoneNo": phoneNumber};
      final response = await authRepo.resendOtp(body);

      if (response['status'] == true) {
        showAppToast(response['message'] ?? '');
        // Restart timer after successful resend
        startTimer();
      } else {
        showAppToast(response['message'] ?? '');
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      // Fluttertoast.showToast(
      //   msg: e.toString().replaceAll("Error during communication", ""),
      // );
    } finally {
      hideLoader(context);
    }
  }
}
