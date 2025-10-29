import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_image_png.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/controllers/profile_controller.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/Logout/logout_popup.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';

class SettingsTab extends StatelessWidget {
  final AppSizer sizer;
  final ProfileController controller;
  final BuildContext context;

  const SettingsTab({
    super.key,
    required this.sizer,
    required this.controller,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(sizer.w(20)),
      child: Column(
        children: [
          // Account Setting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.accountSetting,
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    imageUrl: AppImagesPng.settingProfile,
                    title: AppStrings.profileInformation,
                    onTap: () {
                      context.push(AppConstants.editProfileRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppImagesPng.password,
                    title: AppStrings.changePasswords,
                    onTap: () {
                      context.push(AppConstants.changePasswordRoute);
                    },
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Help & Feedback Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.helpAndSupport,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    imageUrl: AppImagesPng.messageQuestion,
                    title: AppStrings.helpSupport,
                    onTap: () {
                      context.push(AppConstants.helpSupportRoute);
                    },
                    context: context,
                  ),
                  _buildSettingItem(
                    imageUrl: AppImagesPng.documentText,
                    title: AppStrings.termsAndConditionss,
                    onTap: () {
                      context.push(AppConstants.termsAndConditionsRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppImagesPng.privacyPolicy,
                    title: AppStrings.privacyPolicy,
                    onTap: () {
                      context.push(AppConstants.privacyPolicyRoute);
                    },
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Setting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.setting,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ],
          ),
          SizedBox(height: sizer.h(8)),
          Card(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: EdgeInsets.all(sizer.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    imageUrl: AppImagesPng.notificationStatus,
                    title: AppStrings.notification,
                    onTap: () {
                      context.push(AppConstants.notificationRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppImagesPng.logout,
                    title: AppStrings.logOut,
                    onTap: () {
                      Get.dialog(const LogoutPopup(), barrierDismissible: true);
                    },
                    context: context,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: AppStrings.deletedAccount,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required String title,
    required VoidCallback onTap,
    String? imageUrl,
    Color? textColor,
    Widget? trailing,
    required BuildContext context,
  }) {
    AppSizer sizer = AppSizer(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: sizer.h(16)),
        child: Row(
          children: [
            if (imageUrl != null) ...[
              Image.asset(imageUrl, width: sizer.w(20), height: sizer.h(20)),
              SizedBox(width: sizer.w(16)),
            ],
            Expanded(
              child: AppText(
                text: title,
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: textColor ?? AppColors.black,
              ),
            ),
            if (trailing != null)
              trailing
            else if (imageUrl != null)
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.black,
                size: sizer.w(16),
              ),
          ],
        ),
      ),
    );
  }
}
