import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/models/verify_otp_model.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';

class VerifyOtpController extends GetxController {
  // ----------------------TextEditingControllers----------------------
  final TextEditingController otpController = TextEditingController();

  // ----------------------Repository----------------------
  final AuthRepo authRepo = AuthRepo();
  final UserPreferences prefs = UserPreferences();

  // ----------------------Api Call----------------------
  Future<void> verifyOtp(
    BuildContext context, {
    required String phoneNumber,
    required String route,
    String? extra,
  }) async {
    try {
      context.loaderOverlay.show();
      final body = {"phoneNo": phoneNumber, "otp": otpController.text};

      final response = await authRepo.verifyOtp(body);
      final model = VerifyOtpModel.fromJson(response);
      if (model.status == true) {
        prefs.setIsLoggedIn(true);
        await prefs.setToken(model.token);
        await prefs.setUserId(model.data.id);
        AppSnackBar.showToast(message: model.message);

        if (extra != null) {
          context.push(route, extra: extra);
        } else {
          context.push(route);
        }
        
        otpController.clear();
      } else {
        AppSnackBar.showToast(message: model.message);
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      AppSnackBar.showToast(
        message: e.toString().replaceAll("Error during communication", ""),
      );
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  // For resend otp
  Future<void> resendOtp(
    BuildContext context, {
    required String phoneNumber,
  }) async {
    try {
      context.loaderOverlay.show();
      final body = {"phoneNo": phoneNumber};
      final response = await authRepo.resendOtp(body);

      if (response['status'] == true) {
        AppSnackBar.showToast(message: response['message'] ?? '');
      } else {
        AppSnackBar.showToast(message: response['message'] ?? '');
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      AppSnackBar.showToast(
        message: e.toString().replaceAll("Error during communication", ""),
      );
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }
}
