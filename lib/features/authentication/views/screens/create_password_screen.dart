import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/authentication/controllers/auth_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class CreatePasswordScreen extends StatelessWidget {
  CreatePasswordScreen({super.key});

  final AuthController authController = Get.put(AuthController());
  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(title: ''),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: appSizer.h(25)),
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
                    label: AppStrings.newPassword(context),
                    hintText: AppStrings.createNewPassword(context),
                    controller: authController.passwordController,
                    isVisible: authController.obscurePassword.value,
                    onToggleVisibility: authController.togglePasswordVisibility,
                    appSizer: appSizer,
                  ),
                ),
                SizedBox(height: appSizer.h(16)),

                Obx(
                  () => AppPasswordField(
                    label: AppStrings.confirmPassword(context),
                    hintText: AppStrings.confirmPassword(context),
                    controller: authController.confirmPasswordController,
                    isVisible: authController.obscureConfirmPassword.value,
                    onToggleVisibility:
                        authController.toggleConfirmPasswordVisibility,
                    appSizer: appSizer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(20),
            vertical: appSizer.h(25),
          ),
          child: AppButton(
            borderRadius: appSizer.w(10),
            color: AppColors.goldenAmber2,
            textColor: AppColors.white,
            fontWeight: FontWeight.w700,
            height: appSizer.h(44),
            onPressed: () {
              context.go(AppConstants.loginRoute);
            },
            text: AppStrings.changePassword(context),
          ),
        ),
      ),
    );
  }
}
