import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/controllers/profile_controller.dart';

class EditProfileController extends GetxController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  late final ProfileController profileController;

  final RxBool _isSaving = false.obs;
  bool get isSaving => _isSaving.value;

  @override
  void onInit() {
    super.onInit();
    profileController = Get.find<ProfileController>();
    nameController.text = profileController.userName;
    phoneController.text = profileController.userPhone;
    emailController.text = profileController.userEmail;
  }

  Future<void> save() async {
    if (_isSaving.value) return;
    _isSaving.value = true;
    await profileController.updateProfile(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      email: emailController.text.trim(),
    );
    _isSaving.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
