import 'package:get/get.dart';

class SignUpController extends GetxController {
  var obscurePassword = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }
}
