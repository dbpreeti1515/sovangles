import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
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
              _buildPasswordField(
                label: AppStrings.currentPassword,
                hintText: AppStrings.enterCurrentPassword,
                controller: controller.currentPasswordController,
                isVisible: controller.isCurrentPasswordVisible,
                onToggleVisibility: controller.toggleCurrentPasswordVisibility,
                appSizer: appSizer,
              ),

              SizedBox(height: appSizer.h(10)),

              // New Password Field
              _buildPasswordField(
                label: AppStrings.newPassword,
                hintText: AppStrings.enterNewPassword,
                controller: controller.newPasswordController,
                isVisible: controller.isNewPasswordVisible,
                onToggleVisibility: controller.toggleNewPasswordVisibility,
                appSizer: appSizer,
              ),

              SizedBox(height: appSizer.h(10)),

              // Confirm New Password Field
              _buildPasswordField(
                label: AppStrings.confirmNewPassword,
                hintText: AppStrings.enterConfirmNewPassword,
                controller: controller.confirmPasswordController,
                isVisible: controller.isConfirmPasswordVisible,
                onToggleVisibility: controller.toggleConfirmPasswordVisibility,
                appSizer: appSizer,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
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
              onPressed: 
              controller.isSubmitting
                  ? null
                  : () {
                    context.pop();
                      // controller.submitPasswordChange();
                    },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    required AppSizer appSizer,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: label,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
          fontSize: appSizer.w(13),
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(
          hintText: hintText,
          height: appSizer.h(52),
          obscureText: !isVisible,
          maxLines: 1,
          controller: controller,
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: appSizer.w(12),
              vertical: appSizer.h(12),
            ),
            child: SvgPicture.asset(
              AppSvgs.lockIcon,
              height: appSizer.h(20),
              width: appSizer.w(20),
            ),
          ),
          suffixIcon: GestureDetector(
            onTap: onToggleVisibility,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: appSizer.w(12),
                vertical: appSizer.h(12),
              ),
              child: SvgPicture.asset(
                isVisible ? AppSvgs.eyeIcon : AppSvgs.eyeOffIcon,
                color: AppColors.grey1,
                height: appSizer.h(20),
                width: appSizer.w(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
