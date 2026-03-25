import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/views/widgets/reports_header.dart';
import 'package:sovangels/features/report_section/views/widgets/general_area_incident_form.dart';
import 'package:sovangels/features/report_section/views/widgets/metro_station_incident_form.dart';
import 'package:sovangels/features/report_section/views/widgets/anonymous_info_box.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReportsController controller = Get.put(ReportsController());
    final CurrentUserController profileController = Get.put(
      CurrentUserController(),
    );
    AppSizer sizer = AppSizer(context);

    // Sync PageView with selectedTab when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Use a small delay to ensure PageView is fully attached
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
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.deferToChild,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          children: [
            ReportsHeader(controller: controller, sizer: sizer),
            // PageView for swipeable tabs
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: [
                  // General Area Tab (Page 0)
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(sizer.w(20)),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(sizer.w(10)),
                              border: Border.all(
                                color: AppColors.white2,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withAlpha(
                                    (0.1 * 255).round(),
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(sizer.w(8)),
                              child: GeneralAreaIncidentForm(
                                controller: controller,
                                sizer: sizer,
                                status:
                                    profileController
                                        .userOverviewModel
                                        .value
                                        ?.identityVerification
                                        ?.status ??
                                    'pending',
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: sizer.w(20),
                          ),
                          child: AnonymousInfoBox(sizer: sizer),
                        ),
                        SizedBox(height: sizer.h(20)),
                      ],
                    ),
                  ),
                  // Metro Station Tab (Page 1)
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(sizer.w(20)),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(sizer.w(10)),
                              border: Border.all(
                                color: AppColors.white2,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withAlpha(
                                    (0.1 * 255).round(),
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(sizer.w(8)),
                              child: MetroStationIncidentForm(
                                controller: controller,
                                sizer: sizer,
                                status:
                                    profileController
                                        .userOverviewModel
                                        .value
                                        ?.identityVerification
                                        ?.status ??
                                    'pending',
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: sizer.h(20)),
                      ],
                    ),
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
