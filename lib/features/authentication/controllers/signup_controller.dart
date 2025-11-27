import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

class SignUpController extends GetxController {
  // TextEditingControllers
  final TextEditingController nameController = TextEditingController();
  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.ES, nsn: ''),
  );
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ------------------------------- Form Keys -------------------------------
  final formKey = GlobalKey<FormState>();

  // ---------------------Variables---------------------
  final RxBool obscurePassword = false.obs;
  final RxBool checkBox = false.obs;

  // ----------------------Helper Methods----------------------

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> signUp() async {
    final String token = await FirebaseMessaging.instance.getToken() ?? '';
    print("Token: $token");
  }
}
