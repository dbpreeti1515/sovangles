import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/logout_controller.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class LogoutPopup extends StatelessWidget {
  const LogoutPopup({super.key});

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
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(sizer.w(50)),
              ),
              child: Icon(Icons.logout, size: sizer.w(32), color: Colors.red),
            ),

            SizedBox(height: sizer.h(16)),

            // Title
            AppText(
              text: 'Logout',
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              fontSize: sizer.w(20),
            ),

            SizedBox(height: sizer.h(8)),

            // Message
            AppText(
              text: 'Are you sure you want to logout?',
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
                  child: AppButton(
                    text: 'Cancel',
                    color: AppColors.grey1.withOpacity(0.1),
                    textColor: AppColors.grey1,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: sizer.w(8),
                    borderColor: AppColors.grey1.withOpacity(0.3),
                    height: sizer.h(44),
                    onPressed: controller.cancelLogout,
                  ),
                ),
                SizedBox(width: sizer.w(12)),
                Expanded(
                  child: Obx(
                    () => AppButton(
                      text: controller.isLoggingOut
                          ? 'Logging out...'
                          : 'Logout',
                      color: Colors.red,
                      textColor: AppColors.white,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w600,
                      borderRadius: sizer.w(8),
                      borderColor: Colors.red,
                      height: sizer.h(44),
                      onPressed: controller.isLoggingOut
                          ? null
                          : () {
                              Get.deleteAll();
                              context.go(AppConstants.loginRoute);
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
