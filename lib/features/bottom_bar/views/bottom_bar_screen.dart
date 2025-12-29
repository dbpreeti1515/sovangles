import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/features/chatting_section/views/screens/chat_list_screen.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/home_section/views/screens/home_screen.dart';
import 'package:sovangels/features/report_section/views/screens/reports_screen.dart';
import 'package:sovangels/features/profile_section/common_screen/views/profile_screen.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart';
import 'package:sovangels/utils/helper/mobile_status_bar.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/helper/context_helper.dart';
import 'dart:developer' as developer;

class BottomBarScreen extends StatefulWidget {
  const BottomBarScreen({super.key});

  @override
  State<BottomBarScreen> createState() => _BottomBarScreenState();
}

class _BottomBarScreenState extends State<BottomBarScreen> {
  @override
  void initState() {
    super.initState();
    // Update context and restore snackbar when screen is mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateContextAndRestoreSnackbar();
    });
  }

  void _updateContextAndRestoreSnackbar() {
    if (!mounted) return;

    try {
      SosController sosController;
      if (Get.isRegistered<SosController>()) {
        sosController = Get.find<SosController>();
      } else {
        sosController = Get.put(SosController(context: context));
      }

      // Update context with current screen's context
      final safeContext = ContextHelper.getSafeContext(context);
      if (safeContext != null) {
        sosController.context = safeContext;
        // Restore snackbar if it was active
        sosController.restoreEmergencySnackBar(safeContext);
      }
    } catch (e) {
      developer.log('Error updating context in BottomBarScreen: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final BottomBarController controller = Get.put(BottomBarController());

    // Removed SosScreen from the list
    final List<Widget> screens = [
      HomeScreen(),
      const ChatListScreen(),
      const ReportsScreen(),
      const ProfileScreen(),
    ];
    AppSizer sizer = AppSizer(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: MobileStatusBar.lightBackgroundStyle,
      child: Scaffold(
        body: Obx(() {
          int index = controller.currentIndex > 2
              ? controller.currentIndex - 1
              : controller.currentIndex;

          // Update context when tab changes - use a small delay to ensure screen is mounted
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                _updateContextAndRestoreSnackbar();
              }
            });
          });

          return screens[index];
        }),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(sizer.w(20)),
              topRight: Radius.circular(sizer.w(20)),
            ),
            boxShadow: const [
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
                    controller: controller,
                    index: 0,
                    activeIcon: AppSvgs.activeHomeIcon,
                    unActiveIcon: AppSvgs.unActiveHomeIcon,
                    label: AppStrings.home(context),
                    color: AppColors.goldenAmber,
                    context: context,
                  ),
                  _buildTabItem(
                    controller: controller,
                    index: 1,
                    activeIcon: AppSvgs.selectChatIcon,
                    unActiveIcon: AppSvgs.unSelectChatIcon,
                    label: AppStrings.chat(context),
                    color: AppColors.goldenAmber,
                    context: context,
                  ),
                  _buildSosButton(context, sizer),
                  _buildTabItem(
                    controller: controller,
                    index: 2,
                    activeIcon: AppSvgs.selectReportIcon,
                    unActiveIcon: AppSvgs.unSelectReportIcon,
                    label: AppStrings.reports(context),
                    color: AppColors.goldenAmber,
                    context: context,
                  ),
                  _buildTabItem(
                    controller: controller,
                    index: 3,
                    activeIcon: AppSvgs.selectProfileIcon,
                    unActiveIcon: AppSvgs.unSelectProfileIcon,
                    label: AppStrings.profile(context),
                    color: AppColors.goldenAmber,
                    context: context,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSosButton(BuildContext context, AppSizer sizer) {
    return GestureDetector(
      onTap: () {
        showEmergencyAlertDialog(context);
        // UserPreferences().getEmergencySnackBarStatus().then((value) {
        //   if (value == false) {
        //     showEmergencyAlertDialog(context);
        //   } else {
        //     Fluttertoast.showToast(
        //       msg: AppStrings.emergencyAlertAlreadyActive(context),
        //     );
        //   }
        // });
      },
      child: SvgPicture.asset(
        AppSvgs.sosIcon,
        width: sizer.w(70),
        height: sizer.h(70),
      ),
    );
  }

  Widget _buildTabItem({
    required BottomBarController controller,
    required int index,
    required String activeIcon,
    required String unActiveIcon,
    required String label,
    required Color color,
    required BuildContext context,
  }) {
    return Obx(() {
      final isSelected = controller.isTabSelected(
        index >= 2 ? index + 1 : index,
      );
      AppSizer sizer = AppSizer(context);
      return InkWell(
        onTap: () => controller.changeTab(index >= 2 ? index + 1 : index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              isSelected ? activeIcon : unActiveIcon,
              width: sizer.w(30),
              height: sizer.h(30),
            ),
            SizedBox(height: sizer.w(4)),
            AppText(
              text: label,
              fontSize: sizer.w(12),
              fontWeight: FontWeight.w600,
              color: isSelected ? color : AppColors.shelterGrey2,
            ),
          ],
        ),
      );
    });
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_sizer.dart';
// import 'package:sovangels/utils/constants/app_strings.dart';
// import 'package:sovangels/utils/constants/app_svgs.dart';
// import 'package:sovangels/utils/components/text/app_text.dart';
// import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
// import 'package:sovangels/features/home_section/views/screens/home_screen.dart';
// import 'package:sovangels/features/routes_section/views/screens/routes_screen.dart';
// import 'package:sovangels/features/report_section/views/screens/reports_screen.dart';
// import 'package:sovangels/features/profile_section/common_screen/views/settings_screen.dart';
// import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart';

// // context.push('${AppConstants.bottomBarRoute}?index=2'); use navigation to change the initial index

// class BottomBarScreen extends StatelessWidget {
//   final int initialIndex;
//   const BottomBarScreen({super.key, this.initialIndex = 0});

//   @override
//   Widget build(BuildContext context) {
//     final BottomBarController controller = Get.put(BottomBarController());
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       controller.changeTab(initialIndex);
//     });

//     final List<Widget> screens = [
//       const HomeScreen(),
//       const RoutesScreen(),
//       const ReportsScreen(),
//       const SettingsScreen(),
//     ];

//     AppSizer sizer = AppSizer(context);

//     return Scaffold(
//       body: Obx(() {
//         int index = controller.currentIndex > 2
//             ? controller.currentIndex - 1
//             : controller.currentIndex;
//         return screens[index];
//       }),
//       bottomNavigationBar: Container(
//         decoration: BoxDecoration(
//           color: AppColors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(sizer.w(20)),
//             topRight: Radius.circular(sizer.w(20)),
//           ),
//           boxShadow: const [
//             BoxShadow(
//               color: Colors.black12,
//               offset: Offset(0, -1),
//               blurRadius: 4,
//             ),
//           ],
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildTabItem(
//                   controller: controller,
//                   index: 0,
//                   activeIcon: AppSvgs.activeHomeIcon,
//                   unActiveIcon: AppSvgs.unActiveHomeIcon,
//                   label: AppStrings.home(context),
//                   color: AppColors.goldenAmber,
//                   context: context,
//                 ),
//                 _buildTabItem(
//                   controller: controller,
//                   index: 1,
//                   activeIcon: AppSvgs.activeRoutesIcon,
//                   unActiveIcon: AppSvgs.unActiveRoutesIcon,
//                   label: AppStrings.routes(context),
//                   color: AppColors.goldenAmber,
//                   context: context,
//                 ),
//                 _buildSosButton(context, sizer),
//                 _buildTabItem(
//                   controller: controller,
//                   index: 2,
//                   activeIcon: AppSvgs.selectReportIcon,
//                   unActiveIcon: AppSvgs.unSelectReportIcon,
//                   label: AppStrings.reports(context),
//                   color: AppColors.goldenAmber,
//                   context: context,
//                 ),
//                 _buildTabItem(
//                   controller: controller,
//                   index: 3,
//                   activeIcon: AppSvgs.selectProfileIcon,
//                   unActiveIcon: AppSvgs.unSelectProfileIcon,
//                   label: AppStrings.profile(context),
//                   color: AppColors.goldenAmber,
//                   context: context,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSosButton(BuildContext context, AppSizer sizer) {
//     return GestureDetector(
//       onTap: () {
//         showEmergencyAlertDialog(context);
//       },
//       child: SvgPicture.asset(
//         AppSvgs.sosIcon,
//         width: sizer.w(70),
//         height: sizer.h(70),
//       ),
//     );
//   }

//   Widget _buildTabItem({
//     required BottomBarController controller,
//     required int index,
//     required String activeIcon,
//     required String unActiveIcon,
//     required String label,
//     required Color color,
//     required BuildContext context,
//   }) {
//     return Obx(() {
//       final isSelected = controller.isTabSelected(
//         index >= 2 ? index + 1 : index,
//       );
//       AppSizer sizer = AppSizer(context);
//       return InkWell(
//         onTap: () => controller.changeTab(index >= 2 ? index + 1 : index),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             SvgPicture.asset(
//               isSelected ? activeIcon : unActiveIcon,
//               width: sizer.w(30),
//               height: sizer.h(30),
//             ),
//             SizedBox(height: sizer.w(4)),
//             AppText(
//               text: label,
//               fontSize: sizer.w(12),
//               fontWeight: FontWeight.w600,
//               color: isSelected ? color : AppColors.shelterGrey2,
//             ),
//           ],
//         ),
//       );
//     });
//   }
// }
