import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';

class ChangePasswordController extends GetxController {
  // **************************Dependency Injection**************************
  late final ProfileRepo profileRepo;

  ChangePasswordController({ProfileRepo? profileRepo}) {
    this.profileRepo = profileRepo ?? ProfileRepo();
  }

  // **************************Text Editing Controllers**************************
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // **************************Rx Variables**************************
  final RxBool isCurrentPasswordVisible = false.obs;
  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;

  // **************************Helper Methods**************************
  @visibleForTesting
  void showLoader(BuildContext context) {
    context.loaderOverlay.show();
  }

  @visibleForTesting
  void hideLoader(BuildContext context) {
    context.loaderOverlay.hide();
  }

  // Toggle password visibility
  void toggleCurrentPasswordVisibility() {
    isCurrentPasswordVisible.value = !isCurrentPasswordVisible.value;
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  // ---------------------- Api Calling ----------------------
  Future<void> changePassword(BuildContext context) async {
    try {
      showLoader(context);
      final body = {
        "currentPassword": currentPasswordController.text,
        "newPassword": newPasswordController.text,
      };
      final response = await profileRepo.updatePassword(body);
      if (response["status"] == true) {
        if (context.mounted) {
          context.pop();
          AppSnackBar.showSnackbar(
            context: context,
            message: response["message"] ?? '',
          );
        }
        clearAllControllers();
      }
    } catch (e) {
      log(e.toString());
    } finally {
      if (context.mounted) {
        hideLoader(context);
      }
    }
  }

  void clearAllControllers() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    isCurrentPasswordVisible.value = false;
    isNewPasswordVisible.value = false;
    isConfirmPasswordVisible.value = false;
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
