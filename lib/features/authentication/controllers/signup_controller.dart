import 'package:get/get.dart';

class SignUpController extends GetxController {
  // ---------------------Variables---------------------

  var obscurePassword = true.obs;
  var obscureConfirmPassword = true.obs;
  final RxBool checkBox = false.obs;

  // ----------------------Helper Methods----------------------

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }
}
