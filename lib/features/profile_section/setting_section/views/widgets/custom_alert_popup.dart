import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/logout_controller.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class CustomAlertPopup extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final String? description;
  final String? onTapText;
  final VoidCallback? onTap;
  const CustomAlertPopup({
    super.key,
    this.icon,
    this.title,
    this.description,
    this.onTapText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LogoutController());
    final sizer = AppSizer(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(sizer.w(16)),
      ),
      child: Container(
        padding: EdgeInsets.all(sizer.w(24)),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(sizer.w(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: EdgeInsets.all(sizer.w(16)),
              decoration: BoxDecoration(
                color: AppColors.red.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(sizer.w(50)),
              ),
              child: Icon(
                icon ?? Icons.logout,
                size: sizer.w(32),
                color: AppColors.red,
              ),
            ),

            SizedBox(height: sizer.h(16)),

            // Title
            AppText(
              text: title ?? AppStrings.logout(context),
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              fontSize: sizer.w(20),
            ),

            SizedBox(height: sizer.h(8)),

            // Message
            AppText(
              text: description ?? AppStrings.logoutDesc(context),
              fontWeight: FontWeight.w400,
              color: AppColors.grey1,
              fontSize: sizer.w(14),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: sizer.h(24)),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ReusableButton(
                    text: AppStrings.cancel(context),
                    buttonColor: AppColors.grey1.withAlpha((0.1 * 255).round()),
                    textColor: AppColors.grey1,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: sizer.w(8),
                    borderColor: AppColors.grey1.withAlpha((0.3 * 255).round()),
                    height: sizer.h(44),
                    onTap: () => context.pop(),
                  ),
                ),
                SizedBox(width: sizer.w(12)),
                Expanded(
                  child: Obx(
                    () => ReusableButton(
                      text: controller.isLoggingOut
                          ? '....'
                          : onTapText ?? AppStrings.logout(context),
                      buttonColor: AppColors.red,
                      textColor: AppColors.white,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w600,
                      borderRadius: sizer.w(8),
                      borderColor: AppColors.red,
                      height: sizer.h(44),
                      onTap: controller.isLoggingOut
                          ? null
                          : onTap ??
                                () {
                                  Get.deleteAll();
                                  context.go(AppConstants.loginRoute);
                                  Get.put(LanguageController());
                                },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
