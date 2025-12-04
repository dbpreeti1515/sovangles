import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/models/login_model.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class LoginScreenController extends GetxController {
  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ------------------------------- Text Fields Controllers -----------------
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  final TextEditingController passwordController = TextEditingController();

  // ---------------------Variables---------------------
  final RxBool obscurePassword = true.obs;

  // ----------------------Helper Methods----------------------
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  // ----------------------Repository----------------------
  final AuthRepo authRepo = AuthRepo();
  final UserPreferences prefs = UserPreferences();

  Future<void> login(BuildContext context) async {
    final String token = await FirebaseMessaging.instance.getToken() ?? '';
    log("Token: $token");

    try {
      context.loaderOverlay.show();
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "password": passwordController.text,
      };
      final response = await authRepo.login(body);
      final model = LoginModel.fromJson(response);

      if (model.status == true) {
        AppSnackBar.showToast(message: model.message ?? '');
        if (model.data?.isVerified == true) {
          context.go(AppConstants.locationAccesRoute);
          prefs.setIsLoggedIn(true);
          AppSnackBar.showToast(message: model.message ?? '');
        } else {
          context.push(
            AppConstants.verifyOtpRoute,
            extra: {
              'number':
                  "+${phoneController.value.countryCode}${phoneController.value.nsn}",
              'origin': "SignUp",
            },
          );
          AppSnackBar.showToast(message: model.message ?? '');
        }
      } else {
        AppSnackBar.showToast(message: model.message ?? '');
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
      AppSnackBar.showToast(
        message: "An error occurred during login. Please try again.",
      );
    } finally {
      context.loaderOverlay.hide();
    }
  }
}
