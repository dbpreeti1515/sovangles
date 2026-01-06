import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/change_password_controller.dart';
import 'package:sovangels/utils/validators/validators.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChangePasswordController());
    final appSizer = AppSizer(context);
    final formKey = GlobalKey<FormState>();

    return Form(
      key: formKey,
      child: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            controller.clearAllControllers();
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.white1,
          appBar: SimpleAppBar(
            title: AppStrings.changePassword(context),
            showBackButton: true,
            leadingTap: () {
              context.pop();
              controller.clearAllControllers();
            },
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
                      validator: (value) =>
                          Validator.validatePassword(value, context),
                      label: AppStrings.currentPassword(context),
                      hintText: AppStrings.enterCurrentPassword(context),
                      controller: controller.currentPasswordController,
                      isVisible: controller.isCurrentPasswordVisible.value,
                      onToggleVisibility:
                          controller.toggleCurrentPasswordVisibility,
                      appSizer: appSizer,
                    );
                  }),

                  SizedBox(height: appSizer.h(10)),

                  // New Password Field
                  Obx(() {
                    return AppPasswordField(
                      validator: (value) =>
                          Validator.validatePassword(value, context),
                      label: AppStrings.newPassword(context),
                      hintText: AppStrings.enterNewPassword(context),
                      controller: controller.newPasswordController,
                      isVisible: controller.isNewPasswordVisible.value,
                      onToggleVisibility:
                          controller.toggleNewPasswordVisibility,
                      appSizer: appSizer,
                    );
                  }),

                  SizedBox(height: appSizer.h(10)),
                  // Confirm New Password Field
                  Obx(() {
                    return AppPasswordField(
                      validator: (value) => Validator.validateConfirmPassword(
                        value: value,
                        valController: controller.newPasswordController.text,
                        context: context,
                      ),
                      label: AppStrings.confirmNewPassword(context),
                      hintText: AppStrings.enterConfirmNewPassword(context),
                      controller: controller.confirmPasswordController,
                      isVisible: controller.isConfirmPasswordVisible.value,
                      onToggleVisibility:
                          controller.toggleConfirmPasswordVisibility,
                      appSizer: appSizer,
                    );
                  }),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            width: appSizer.w(402),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((.2 * 255).round()),
                  blurRadius: 5,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(
              horizontal: appSizer.w(22),
              vertical: appSizer.h(22),
            ),
            child: SafeArea(
              child: AppButton(
                text: AppStrings.submit(context),
                color: AppColors.goldenAmber2,
                textColor: AppColors.white,
                fontSize: appSizer.w(16),
                fontWeight: FontWeight.w600,
                borderRadius: appSizer.w(10),
                borderColor: AppColors.goldenAmber2,
                height: appSizer.h(44),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    controller.changePassword(context);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
