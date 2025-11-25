import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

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
}
