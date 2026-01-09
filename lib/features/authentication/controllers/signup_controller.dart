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
import 'package:sovangels/features/authentication/models/sign_up_model.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class SignUpController extends GetxController {
  // TextEditingControllers
  final TextEditingController nameController = TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ---------------------Variables---------------------
  final RxBool obscurePassword = false.obs;
  final RxBool obscureConfirmPassword = false.obs;
  final RxBool checkBox = false.obs;

  void clearControllers() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
    checkBox.value = false;
  }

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

  SignUpController({AuthRepo? authRepo, UserPreferences? prefs}) {
    this.authRepo = authRepo ?? AuthRepo();
    this.prefs = prefs ?? UserPreferences();
  }

  @visibleForTesting
  void showLoader(BuildContext context) {
    try {
      context.loaderOverlay.show();
    } catch (e) {
      // Ignore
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

  @visibleForTesting
  Future<String> getFirebaseToken() async {
    String token = '';
    try {
      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();

        // If APNS token is not available, wait and retry
        if (apnsToken == null) {
          log("[DEBUG] APNS token not available yet, waiting...");
          // Wait a bit and retry up to 5 times
          for (int i = 0; i < 5; i++) {
            await Future.delayed(const Duration(seconds: 1));
            apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken != null) {
              log("[DEBUG] APNS token received after ${i + 1} attempt(s)");
              break;
            }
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

  Future<void> signUp(BuildContext context) async {
    String token = await getFirebaseToken();

    try {
      showLoader(context);
      final body = {
        "fullName": nameController.text.trim().capitalize.toString(),
        "email": emailController.text,
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "password": passwordController.text,
        "deviceToken": token,
      };
      final response = await authRepo.signUp(body);
      final model = SignUpModel.fromJson(response);
      log("Model: ${model.user}");
      if (model.status == true) {
        Fluttertoast.showToast(msg: model.message ?? '');
        if (context.mounted) {
          context.push(
            AppConstants.verifyOtpRoute,
            extra: {
              'number':
                  "+${phoneController.value.countryCode}${phoneController.value.nsn}",
              'origin': "SignUp",
            },
          );
          clearControllers();
        }
      } else {
        AppSnackBar.showToast(message: model.message ?? '');
      }
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
    } finally {
      hideLoader(context);
    }
  }
}
