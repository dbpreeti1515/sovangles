import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/controllers/profile_controller.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/overview_tab.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/settings_tab.dart';
import '../../../../core/constants/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final ProfileController controller = Get.put(ProfileController());
    AppSizer sizer = AppSizer(context);

    // Set up navigation callbacks
    controller.setNavigationCallbacks(
      onLogoutCallback: () {
        // Handle logout navigation here
        // For now, just show a message
        Get.snackbar(
          'Navigation',
          'Logout navigation should be handled by parent widget',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      onDeleteAccountCallback: () {
        // Handle delete account navigation here
        // For now, just show a message
        Get.snackbar(
          'Navigation',
          'Delete account navigation should be handled by parent widget',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Positioned(
            top: sizer.h(0),
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(sizer.w(20)),
                  bottomRight: Radius.circular(sizer.w(20)),
                ),
                border: Border(
                  bottom: BorderSide(
                    width: 1,
                    color: AppColors.grey1.withOpacity(0.3),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                sizer.w(21),
                sizer.h(12),
                sizer.w(21),
                sizer.h(12),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: sizer.h(55), bottom: sizer.h(12)),
                child: Column(
                  children: [
                    // Title
                    AppText(
                      text: AppStrings.yourProfile,
                      color: AppColors.primary,
                      fontSize: sizer.w(20),
                      fontWeight: FontWeight.w400,
                    ),
                    const SizedBox(height: 20), // gap: 20px
                    // Subtitle
                    AppText(
                      text: AppStrings.trackYourContributionsAndSafetyImpact,
                      color: AppColors.grey1,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w400,
                    ),
                    const SizedBox(height: 20), // gap: 20px
                    // Tab buttons
                    Obx(
                      () => Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.settingTabBarColor,
                          borderRadius: BorderRadius.circular(sizer.w(20)),
                        ),
                        child: Row(
                          spacing: sizer.w(20),
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.changeTab(0),
                                child: Container(
                                  height: sizer.h(40),
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 0
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(20),
                                    ),
                                  ),
                                  child: Center(
                                    child: AppText(
                                      text: AppStrings.overview,
                                      color: controller.selectedTab == 0
                                          ? AppColors.white
                                          : AppColors.black,
                                      fontWeight: controller.selectedTab == 0
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      fontSize: controller.selectedTab == 0
                                          ? sizer.w(16)
                                          : sizer.w(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.changeTab(1),
                                child: Container(
                                  height: sizer.h(40),
                                  decoration: BoxDecoration(
                                    color: controller.selectedTab == 1
                                        ? AppColors.goldenAmber
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      sizer.h(20),
                                    ),
                                  ),
                                  child: Center(
                                    child: AppText(
                                      text: AppStrings.settings,
                                      color: controller.selectedTab == 1
                                          ? AppColors.white
                                          : AppColors.black,
                                      fontWeight: controller.selectedTab == 1
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      fontSize: controller.selectedTab == 1
                                          ? sizer.w(16)
                                          : sizer.w(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Body content positioned below the custom AppBar
          Positioned(
            top: sizer.h(230),
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(
              () => controller.selectedTab == 0
                  ? OverviewTab(sizer: sizer, controller: controller)
                  : SettingsTab(
                      sizer: sizer,
                      controller: controller,
                      context: context,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
