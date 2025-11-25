// otp_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

class AuthController extends GetxController {
  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ------------------------------- Text Editing Controllers -----------------
  final TextEditingController otpController = TextEditingController();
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
}
