import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/authentication/controllers/forgot_password_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/validators/validators.dart';

class CreatePasswordScreen extends StatelessWidget {
  final String? phoneNumber;
  CreatePasswordScreen({super.key, this.phoneNumber});

  final ForgotPasswordController controller = Get.find();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    controller.phoneNumber.value = phoneNumber ?? "";
    final appSizer = AppSizer(context);
    return Form(
      key: formKey,
      child: Scaffold(
        backgroundColor: AppColors.white1,
        appBar: SimpleAppBar(
          title: AppStrings.createPassword(context),
          showBackButton: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: appSizer.w(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: appSizer.h(10)),
                  AppText(
                    text: AppStrings.createPassword(context),
                    fontWeight: FontWeight.w700,
                    fontSize: appSizer.w(20),
                    color: AppColors.primary,
                  ),
                  SizedBox(height: appSizer.h(5)),
                  AppText(
                    maxLines: 4,
                    text: AppStrings.changePasswordDesc(context),
                    fontSize: appSizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey1,
                  ),
                  SizedBox(height: appSizer.h(21)),

                  Obx(
                    () => AppPasswordField(
                      validator: (value) =>
                          Validator.validatePassword(value, context),
                      label: AppStrings.newPassword(context),
                      hintText: AppStrings.createNewPassword(context),
                      controller: controller.passwordController,
                      isVisible: controller.obscurePassword.value,
                      onToggleVisibility: controller.togglePasswordVisibility,
                      appSizer: appSizer,
                    ),
                  ),
                  SizedBox(height: appSizer.h(16)),

                  Obx(
                    () => AppPasswordField(
                      validator: (value) => Validator.validateConfirmPassword(
                        value: value,
                        valController: controller.passwordController.text,
                        context: context,
                      ),
                      label: AppStrings.confirmPassword(context),
                      hintText: AppStrings.confirmPassword(context),
                      controller: controller.confirmPasswordController,
                      isVisible: controller.obscureConfirmPassword.value,
                      onToggleVisibility:
                          controller.toggleConfirmPasswordVisibility,
                      appSizer: appSizer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(20),
            vertical: appSizer.h(30),
          ),
          child: SafeArea(
            child: AppButton(
              borderRadius: appSizer.w(10),
              color: AppColors.goldenAmber2,
              textColor: AppColors.white,
              fontWeight: FontWeight.w700,
              height: appSizer.h(44),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  controller.createPassword(context);
                }
              },
              text: AppStrings.changePassword(context),
            ),
          ),
        ),
      ),
    );
  }
}
