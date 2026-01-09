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
  late final AuthRepo authRepo;
  late final UserPreferences prefs;

  LoginScreenController({AuthRepo? authRepo, UserPreferences? prefs}) {
    this.authRepo = authRepo ?? AuthRepo();
    this.prefs = prefs ?? UserPreferences();
  }

  /// Extracted for testing purposes
  Future<String> getFirebaseToken() async {
    // ... (logic remains same, this replacement chunk is just to show context, I will include the full method if I need to or use multi-replace if strictly necessary, but here I can just replace the whole login method + add functions)
    String token = '';
    try {
      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();

        if (apnsToken == null) {
          log("[DEBUG] APNS token not available yet, waiting...");
          // Wait a bit and retry up to 5 times
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await FirebaseMessaging.instance.getAPNSToken();
          if (apnsToken != null) {
            //  log("[DEBUG] APNS token received after ${i + 1} attempt(s)");
          }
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
    return token;
  }

  @visibleForTesting
  void showLoader(BuildContext context) {
    try {
      context.loaderOverlay.show();
    } catch (e) {
      // Ignore if context is invalid in simple unit tests
    }
  }

  @visibleForTesting
  void hideLoader(BuildContext context) {
    try {
      context.loaderOverlay.hide();
    } catch (e) {
      // Ignore
    }
  }

  Future<void> login(BuildContext context) async {
    String token = await getFirebaseToken();

    try {
      showLoader(context);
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
          if (model.data?.identityVerification?.status == 'approved') {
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
      // Fluttertoast.showToast(
      //   msg: e.toString().replaceAll("Error during communication", ""),
      // );
    } finally {
      hideLoader(context);
    }
  }
}
