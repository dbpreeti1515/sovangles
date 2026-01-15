import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/profile_section/overview_section/views/screens/overview_tab.dart';
import 'package:sovangels/utils/components/loader/animation_refresh_indicator.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/views/settings_tab.dart';
import '../../../../utils/constants/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    final ProfileController controller = Get.put(ProfileController());
    final CurrentUserController currentUserController =
        Get.find<CurrentUserController>();
    AppSizer sizer = AppSizer(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 10), () {
        if (controller.pageController.hasClients) {
          final currentPage = controller.pageController.page?.round() ?? 0;
          if (currentPage != controller.selectedTab.value) {
            controller.pageController.jumpToPage(controller.selectedTab.value);
          }
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: LottiePullToRefresh(
        onRefresh: () async {
          await currentUserController.getProfileOverview();
        },
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                sizer.w(21),
                sizer.h(12),
                sizer.w(21),
                sizer.h(12),
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(sizer.w(20)),
                  bottomRight: Radius.circular(sizer.w(20)),
                ),
                border: Border(
                  bottom: BorderSide(
                    width: 1,
                    color: AppColors.grey1.withAlpha((0.3 * 255).round()),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.1 * 255).round()),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.only(top: sizer.h(55), bottom: sizer.h(12)),
                child: Column(
                  children: [
                    // Title
                    AppText(
                      text: AppStrings.yourProfile(context),
                      color: AppColors.black1,
                      fontSize: sizer.w(20),
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: sizer.h(5)),
                    // Subtitle
                    AppText(
                      text: AppStrings.trackYourContributionsAndSafetyImpact(
                        context,
                      ),
                      color: AppColors.grey1,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: sizer.h(20)),
                    // Tab buttons
                    Obx(() {
                      return Container(
                        height: sizer.h(38),
                        padding: EdgeInsets.all(sizer.w(3)),
                        decoration: BoxDecoration(
                          color: AppColors.settingTabBarColor,
                          borderRadius: BorderRadius.circular(sizer.w(13)),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Sliding highlight
                            AnimatedAlign(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              alignment: controller.selectedTab.value == 0
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Container(
                                width:
                                    (mq.width - sizer.w(42)) /
                                    2, // matches each Expanded
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.goldenAmber,
                                  borderRadius: BorderRadius.circular(
                                    sizer.h(13),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              spacing: sizer.w(20),
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => controller.changeTab(0),
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Center(
                                        child: AppText(
                                          text: AppStrings.overview(context),
                                          color:
                                              controller.selectedTab.value == 0
                                              ? AppColors.white
                                              : AppColors.black,
                                          fontWeight:
                                              controller.selectedTab.value == 0
                                              ? FontWeight.w500
                                              : FontWeight.w400,
                                          fontSize: sizer.w(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => controller.changeTab(1),
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Center(
                                        child: AppText(
                                          text: AppStrings.settings(context),
                                          color:
                                              controller.selectedTab.value == 1
                                              ? AppColors.white
                                              : AppColors.black1,
                                          fontWeight:
                                              controller.selectedTab.value == 1
                                              ? FontWeight.w500
                                              : FontWeight.w400,
                                          fontSize: sizer.w(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            // PageView for swipeable tabs
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: [
                  OverviewTab(sizer: sizer),
                  SettingsTab(
                    sizer: sizer,
                    controller: controller,
                    context: context,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
