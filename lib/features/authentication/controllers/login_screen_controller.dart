// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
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
  final RxBool obscurePassword = false.obs;

  void clearControllers() {
    phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
    passwordController.clear();
  }

  // ----------------------Helper Methods----------------------
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  // ----------------------Repository----------------------
  final AuthRepo authRepo = AuthRepo();
  final UserPreferences prefs = UserPreferences();

  Future<void> login(BuildContext context) async {
    String token = '';
    try {
      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();

        // If APNS token is not available, wait and retry
        if (apnsToken == null) {
          log("[DEBUG] APNS token not available yet, waiting...");
          // Wait a bit and retry up to 5 times
         // for (int i = 0; i < 5; i++) {
            await Future.delayed(const Duration(seconds: 1));
            apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken != null) {
            //  log("[DEBUG] APNS token received after ${i + 1} attempt(s)");
             // break;
            }
         // }
        } else {
          log("[DEBUG] APNS Token retrieved: $apnsToken");
        }
      }

      // Get FCM token
      token = await FirebaseMessaging.instance.getToken() ?? '';
      log("Token: $token");
    } on FirebaseException catch (e) {
      if (e.code == 'apns-token-not-set') {
        log("[DEBUG] APNS token not set yet: ${e.message}");
        token = '';
      } else {
        log("[DEBUG] Error getting token: ${e.code} - ${e.message}");
        token = '';
      }
    } catch (e) {
      log("[DEBUG] Unexpected error getting token: $e");
      token = '';
    }

    try {
      context.loaderOverlay.show();
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "password": passwordController.text,
        "deviceToken": token,
      };
      final response = await authRepo.login(body);
      final model = LoginModel.fromJson(response);
      log("**********************${response.toString()}");
      if (model.status == true) {
        if (model.data?.isVerified == true) {
          prefs.setIsLoggedIn(true);
          prefs.setToken(model.token ?? '');
          prefs.setUserId(model.data?.id ?? '');

          AppSnackBar.showSnackbar(
            context: context,
            message: model.message ?? '',
          );
          if (model.data?.identityVerified == true) {
            context.go(AppConstants.locationAccesRoute);
          } else {
            context.go(AppConstants.verifyIdScreen, extra: "Auth_FLow");
          }
        } else {
          context.push(
            AppConstants.verifyOtpRoute,
            extra: {
              'number':
                  "+${phoneController.value.countryCode}${phoneController.value.nsn}",
              'origin': "SignUp",
            },
          );
          Fluttertoast.showToast(msg: model.message ?? '');
          clearControllers();
        }
      } else {
        Fluttertoast.showToast(msg: model.message ?? '');
      }
    } catch (e, stackTrace) {
      log("Error: $stackTrace");
      Fluttertoast.showToast(
        msg: e.toString().replaceAll("Error during communication", ""),
      );
    } finally {
      context.loaderOverlay.hide();
    }
  }
}
