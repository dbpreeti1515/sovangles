// ignore_for_file: use_build_context_synchronously
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class ForgotPasswordController extends GetxController {
  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ------------------------------- Text Editing Controllers -----------------
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );

  // ---------------------Variables---------------------
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  // ----------------------Helper Methods----------------------
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  // ----------------------Repository----------------------
  late final AuthRepo authRepo;
  late final UserPreferences prefs;

  ForgotPasswordController({AuthRepo? authRepo, UserPreferences? prefs}) {
    this.authRepo = authRepo ?? AuthRepo();
    this.prefs = prefs ?? UserPreferences();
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
  void showAppSnackbar(BuildContext context, String message) {
    AppSnackBar.showSnackbar(context: context, message: message);
  }

  @visibleForTesting
  void navigateToVerifyOtp(BuildContext context) {
    context.push(
      AppConstants.verifyOtpRoute,
      extra: {
        'number':
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        'origin': "ForgotPassword",
      },
    );
  }

  @visibleForTesting
  void navigateToLogin(BuildContext context) {
    context.go(AppConstants.loginRoute);
  }

  // ----------------------Api Call----------------------
  Future<void> forgotPassword(BuildContext context) async {
    try {
      showLoader(context);
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
      };

      final response = await authRepo.forgotPassword(body);
      if (response['status'] == true) {
        showToast(response['message'] ?? '');
        navigateToVerifyOtp(context);
        phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
      } else {
        showToast(response['message'] ?? '');
      }
    } catch (e) {
      showToast(e.toString().replaceAll("Error during communication", ""));
    } finally {
      hideLoader(context);
    }
  }

  // *********************** Create Password **************************
  Future<void> createPassword(BuildContext context) async {
    try {
      showLoader(context);
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "newPassword": passwordController.text,
      };
      final response = await authRepo.createPassword(body);
      if (response['status'] == true) {
        if (context.mounted) {
          navigateToLogin(context);
          showAppSnackbar(context, response["message"] ?? '');
          clearControllers();
        }
      }
    } catch (e, st) {
      log(e.toString());
      log(st.toString());
    } finally {
      hideLoader(context);
    }
  }

  void clearControllers() {
    passwordController.clear();
    confirmPasswordController.clear();
    phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
  }
}
