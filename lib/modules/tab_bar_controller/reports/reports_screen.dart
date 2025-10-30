import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/controllers/reports_controller.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/widgets/reports_header.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/widgets/general_area_incident_form.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/widgets/metro_station_incident_form.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/widgets/anonymous_info_box.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReportsController controller = Get.put(ReportsController());
    AppSizer sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ReportsHeader(controller: controller, sizer: sizer),
          // Scrollable Main Content Area
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(sizer.w(20)),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(sizer.w(10)),
                        border: Border.all(color: AppColors.white2, width: 1),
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
                        child: Obx(() {
                          if (controller.selectedTab.value == 0) {
                            return GeneralAreaIncidentForm(
                              controller: controller,
                              sizer: sizer,
                            );
                          } else if (controller.selectedTab.value == 1) {
                            return MetroStationIncidentForm(
                              controller: controller,
                              sizer: sizer,
                            );
                          } else {
                            return SizedBox.shrink();
                          }
                        }),
                      ),
                    ),
                  ),
                  Obx(
                    () => controller.selectedTab.value == 0
                        ? Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: sizer.w(20),
                            ),
                            child: AnonymousInfoBox(sizer: sizer),
                          )
                        : SizedBox.shrink(),
                  ),
                  SizedBox(height: sizer.h(20)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
