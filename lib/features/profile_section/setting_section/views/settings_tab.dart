import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/custom_alert_popup.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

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
    final SosController sosController = Get.put(SosController());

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
                text: AppStrings.accountSetting(context),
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
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(12),
                vertical: sizer.h(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    imageUrl: AppSvgs.profile,
                    title: AppStrings.profileInformation(context),
                    onTap: () {
                      context.push(AppConstants.editProfileRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppSvgs.changePassword,
                    title: AppStrings.changePasswords(context),
                    onTap: () {
                      context.push(AppConstants.changePasswordRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppSvgs.emergencyCall,
                    title: AppStrings.emergencyContacts(context),
                    onTap: () {
                      context.push(AppConstants.emergencyContactRoute);
                    },
                    context: context,
                  ),
                  _buildSettingItem(
                    imageUrl: AppSvgs.worldIcon,
                    title: AppStrings.changeLanguage(context),
                    onTap: () {
                      context.push(AppConstants.changeLanguageRoute);
                    },
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: sizer.h(20)),

          // Help & Feedback Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.helpAndSupport(context),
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
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(12),
                vertical: sizer.h(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    imageUrl: AppSvgs.helpSupport,
                    title: AppStrings.helpSupport(context),
                    onTap: () {
                      context.push(AppConstants.helpSupportRoute);
                    },
                    context: context,
                  ),
                  _buildSettingItem(
                    imageUrl: AppSvgs.termsAndConditions,
                    title: AppStrings.termsAndConditionss(context),
                    onTap: () {
                      context.push(AppConstants.termsAndConditionsRoute);
                    },
                    context: context,
                  ),

                  _buildSettingItem(
                    imageUrl: AppSvgs.privacyPolicy,
                    title: AppStrings.privacyPolicy(context),
                    onTap: () {
                      context.push(AppConstants.privacyPolicyRoute);
                    },
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: sizer.h(20)),

          // Setting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppText(
                text: AppStrings.setting(context),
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
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(12),
                vertical: sizer.h(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingItem(
                    context: context,
                    imageUrl: AppSvgs.notification,
                    title: AppStrings.notification(context),
                    onTap: () {
                      context.push(AppConstants.notificationRoute);
                    },
                  ),

                  Obx(() {
                    final bool isDisabled =
                        sosController.isSnackBarActive.value;

                    return _buildSettingItem(
                      imageUrl: AppSvgs.logout,
                      title: AppStrings.logOut(context),
                      context: context,
                      onTap: isDisabled
                          ? () {
                              CustomAlertPopup.showCustomAlertPopup(
                                context: context,
                                icon: Icons.warning_amber_rounded,
                                title: AppStrings.logoutUnavailable(context),
                                description:
                                    AppStrings.logoutBlockedDueToActiveAlert(
                                      context,
                                    ),
                                isSingle: true,
                                onTapText: AppStrings.gotIt(context),
                                onTap: () {
                                  context.pop(); // close popup
                                },
                              );
                            }
                          : () {
                              CustomAlertPopup.showCustomAlertPopup(
                                context: context,
                                icon: Icons.logout,
                                title: AppStrings.logOut(context),
                                description: AppStrings.logoutDesc(context),
                                onTapText: AppStrings.yes(context),
                                onTap: () async {
                                  controller.logout(context);
                                },
                              );
                            },
                    );
                  }),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() {
                        final bool isDisabled =
                            sosController.isSnackBarActive.value;
                        return GestureDetector(
                          onTap: isDisabled
                              ? () {
                                  CustomAlertPopup.showCustomAlertPopup(
                                    context: context,
                                    icon: Icons.warning_amber_rounded,
                                    title: AppStrings.deleteAccountUnavailable(
                                      context,
                                    ),
                                    description:
                                        AppStrings.deleteAccountBlockedDueToActiveAlert(
                                          context,
                                        ),
                                    isSingle: true,
                                    onTapText: AppStrings.gotIt(context),
                                    onTap: () {
                                      context.pop();
                                    },
                                  );
                                }
                              : () {
                                  CustomAlertPopup.showCustomAlertPopup(
                                    context: context,
                                    icon: Icons.delete,
                                    title: AppStrings.deleteAccount(context),
                                    description: AppStrings.deleteAccountDesc(
                                      context,
                                    ),
                                    onTapText: AppStrings.yes(context),
                                    onTap: () async {
                                      controller.deleteAccount(context);
                                    },
                                  );
                                },
                          child: AppText(
                            text: AppStrings.deleteAccount(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w600,
                            color: AppColors.red,
                          ),
                        );
                      }),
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
        padding: EdgeInsets.symmetric(vertical: sizer.h(12)),
        child: Row(
          children: [
            if (imageUrl != null) ...[
              SvgPicture.asset(
                imageUrl,
                width: sizer.w(20),
                height: sizer.h(20),
              ),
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
