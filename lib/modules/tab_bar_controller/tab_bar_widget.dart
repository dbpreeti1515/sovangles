import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/controllers/tab_bar_controller.dart';
import 'package:sovangels/modules/tab_bar_controller/home/home_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/routes/routes_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/sos/sos_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/reports_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/settings_screen.dart';

class TabBarWidget extends StatelessWidget {
  const TabBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final TabBarController controller = Get.put(TabBarController());

    final List<Widget> screens = [
      const HomeScreen(),
      const RoutesScreen(),
      const SosScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];
    AppSizer as = AppSizer(context);

    return Scaffold(
      body: Obx(() => screens[controller.currentIndex]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(as.w(20)),
            topRight: Radius.circular(as.w(20)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -1),
              blurRadius: 4,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTabItem(
                  controller,
                  0,
                  AppSvgs.homeIcon,
                  'HOME',
                  AppColors.goldenAmber,
                  context,
                ),
                _buildTabItem(
                  controller,
                  1,
                  AppSvgs.routesIcon,
                  'ROUTES',
                  AppColors.goldenAmber,
                  context,
                ),
                _buildTabItem(
                  controller,
                  2,
                  AppSvgs.sosIcon,
                  'SOS',
                  Colors.red,
                  context,
                ),
                _buildTabItem(
                  controller,
                  3,
                  AppSvgs.reportIcon,
                  'REPORT',
                  AppColors.goldenAmber,
                  context,
                ),
                _buildTabItem(
                  controller,
                  4,
                  AppSvgs.profileIcon,
                  'PROFILE',
                  AppColors.goldenAmber,
                  context,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(
    TabBarController controller,
    int index,
    String icon,
    String label,
    Color color,
    BuildContext context,
  ) {
    return Obx(() {
      final isSelected = controller.isTabSelected(index);
      AppSizer as = AppSizer(context);
      return GestureDetector(
        onTap: () => controller.changeTab(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (index == 2) ...[
                SvgPicture.asset(
                  AppSvgs.sosIcon,
                  width: as.w(60),
                  height: as.h(60),
                ),
              ] else ...[
                SvgPicture.asset(
                  icon,
                  width: as.w(30),
                  height: as.h(30),
                  color: isSelected ? color : AppColors.shelterGrey2,
                ),
                SizedBox(height: as.w(4)),
                AppText(
                  text: label,
                  fontSize: as.w(12),
                  fontWeight: FontWeight.w600,
                  color: isSelected ? color : AppColors.shelterGrey2,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
