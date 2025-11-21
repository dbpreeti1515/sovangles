import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

class SignUpController extends GetxController {
  // TextEditingControllers
  final TextEditingController nameController = TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(
      isoCode: IsoCode.ES,
      nsn: '',
    ),
  );
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ---------------------Variables---------------------
  final RxBool obscurePassword = true.obs;
  final RxBool checkBox = false.obs;

  // ----------------------Helper Methods----------------------

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }
}
