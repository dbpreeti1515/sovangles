import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/features/home_section/widgets/incident_card.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/helper/geocoding_helper.dart';

void showReportDetailsBottomSheet(
  BuildContext context,
  ReportDetailData report,
) {
  // Initialize controller with the single report
  final controller = Get.put(IncidentSheetController());
  controller.updateReportDetailIncidents([report]);
  // Set incident tags from the report
  controller.incidentTags.value =
      report.incidentType?.map((e) => e.name ?? '').toList() ?? [];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      final sizer = AppSizer(context);

      return Container(
        constraints: BoxConstraints(maxHeight: sizer.h(450)),
        decoration: BoxDecoration(
          color: AppColors.white1,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(sizer.w(16)),
          ),
        ),
        padding: EdgeInsets.all(sizer.w(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Center(
              child: Container(
                width: sizer.w(40),
                height: 4,
                margin: EdgeInsets.only(bottom: sizer.h(12)),
                decoration: BoxDecoration(
                  color: AppColors.grey2,
                  borderRadius: BorderRadius.circular(sizer.w(8)),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () {
                  Get.delete<IncidentSheetController>();
                  context.pop();
                },
                child: Icon(
                  CupertinoIcons.xmark_circle,
                  size: sizer.w(28),
                  color: AppColors.grey1,
                ),
              ),
            ),
            SizedBox(height: sizer.h(12)),

            /// CONTENT
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<AddressResult>(
                      future: getAddressFromLatLng(
                        latitude: report.lat,
                        longitude: report.lng,
                      ),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Text('Fetching location...');
                        }

                        final data = snapshot.data!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: data.address,
                              fontSize: sizer.w(17),
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                              maxLines: 2,
                            ),
                            if (data.subAddress.isNotEmpty)
                              AppText(
                                text: data.subAddress,
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w400,
                                color: AppColors.greyText6,
                                maxLines: 2,
                              ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: sizer.h(12)),
                    // Use incident_card.dart for the report display
                    buildIncidentCard(
                      context,
                      sizer: sizer,
                      controller: controller,
                      incident: report,
                      index: 0, // Only one report, so index is always 0
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
