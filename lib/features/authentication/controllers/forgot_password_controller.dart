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
  final AuthRepo authRepo = AuthRepo();
  final UserPreferences prefs = UserPreferences();

  // ----------------------Api Call----------------------
  Future<void> forgotPassword(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
      };

      final response = await authRepo.forgotPassword(body);
      if (response['status'] == true) {
        Fluttertoast.showToast(msg: response['message']);
        context.push(
          AppConstants.verifyOtpRoute,
          extra: {
            'number':
                "+${phoneController.value.countryCode}${phoneController.value.nsn}",
            'origin': "ForgotPassword",
          },
        );
        phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
      } else {
        Fluttertoast.showToast(msg: response['message']);
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString().replaceAll("Error during communication", ""),
      );
    } finally {
      context.loaderOverlay.hide();
    }
  }

  // *********************** Create Password **************************
  Future<void> createPassword(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "newPassword": passwordController.text,
      };
      final response = await authRepo.createPassword(body);
      if (response['status'] == true) {
        if (context.mounted) {
          context.go(AppConstants.loginRoute);
          AppSnackBar.showSnackbar(
            context: context,
            message: response["message"] ?? '',
          );
          clearControllers();
        }
      }
    } catch (e, st) {
      log(e.toString());
      log(st.toString());
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  void clearControllers() {
    passwordController.clear();
    confirmPasswordController.clear();
    phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
  }
}
