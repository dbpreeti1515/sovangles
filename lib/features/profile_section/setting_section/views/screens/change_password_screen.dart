import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/change_password_controller.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChangePasswordController());
    final appSizer = AppSizer(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: AppText(
          text: 'Change Password',
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: appSizer.w(18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(appSizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Password Field
              Obx(() {
                return AppPasswordField(
                  label: AppStrings.currentPassword,
                  hintText: AppStrings.enterCurrentPassword,
                  controller: controller.currentPasswordController,
                  isVisible: controller.isCurrentPasswordVisible,
                  onToggleVisibility:
                      controller.toggleCurrentPasswordVisibility,
                  appSizer: appSizer,
                );
              }),

              SizedBox(height: appSizer.h(10)),

              // New Password Field
              Obx(() {
                return AppPasswordField(
                  label: AppStrings.newPassword,
                  hintText: AppStrings.enterNewPassword,
                  controller: controller.newPasswordController,
                  isVisible: controller.isNewPasswordVisible,
                  onToggleVisibility: controller.toggleNewPasswordVisibility,
                  appSizer: appSizer,
                );
              }),

              SizedBox(height: appSizer.h(10)),

              // Confirm New Password Field
              Obx(() {
                return AppPasswordField(
                  label: AppStrings.confirmNewPassword,
                  hintText: AppStrings.enterConfirmNewPassword,
                  controller: controller.confirmPasswordController,
                  isVisible: controller.isConfirmPasswordVisible,
                  onToggleVisibility:
                      controller.toggleConfirmPasswordVisibility,
                  appSizer: appSizer,
                );
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: appSizer.w(22),
          right: appSizer.w(22),
          bottom: appSizer.h(22),
          top: appSizer.h(10),
        ),
        child: Obx(
          () => AppButton(
            text: controller.isSubmitting ? 'Submitting...' : 'Submit',
            color: AppColors.goldenAmber2,
            textColor: AppColors.white,
            fontSize: appSizer.w(16),
            fontWeight: FontWeight.w600,
            borderRadius: appSizer.w(10),
            borderColor: AppColors.goldenAmber2,
            height: appSizer.h(44),
            onPressed: controller.isSubmitting
                ? null
                : () {
                    context.pop();
                    // controller.submitPasswordChange();
                  },
          ),
        ),
      ),
    );
  }
}
