import 'package:get/get.dart';

class SignUpController extends GetxController {
  // Observable for password visibility
  var isPasswordHidden = true.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }
}
