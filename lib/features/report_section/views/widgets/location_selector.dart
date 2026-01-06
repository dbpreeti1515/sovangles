import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/controller/select_location_controller.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/features/report_section/models/location_data.dart';

class LocationSelector extends StatelessWidget {
  final ReportsController controller;
  final AppSizer sizer;
  final bool isMetroMode;

  const LocationSelector({
    super.key,
    required this.controller,
    required this.sizer,
    this.isMetroMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.addLocation(context),
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w500,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: sizer.w(4)),
        Container(
          decoration: BoxDecoration(
            color: AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(12)),
            border: Border.all(color: AppColors.white2, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sizer.w(15),
              vertical: sizer.w(12),
            ),
            child: Row(
              children: [
                SvgPicture.asset(AppSvgs.locationOnIcon, width: sizer.w(24)),
                SizedBox(width: sizer.w(8)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final location = controller.location.value;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: location.isEmpty
                                  ? AppStrings.addLocation(context)
                                  : location,
                              fontSize: sizer.w(14),
                              fontWeight: FontWeight.w600,
                              color: AppColors.black1,
                            ),
                            if (location.isEmpty)
                              SizedBox(
                                width: sizer.w(190),
                                child: AppText(
                                  text: AppStrings.selectLocationForReport(
                                    context,
                                  ),
                                  fontSize: sizer.w(12),
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.shelterGrey,
                                  maxLines: 1,
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    FocusManager.instance.primaryFocus?.unfocus();

                    final previousLocation = controller.location.value;
                    final previousLat = controller.locationLat.value;
                    final previousLng = controller.locationLng.value;
                    controller.setLocation('');

                    if (Get.isRegistered<SelectLocationController>()) {
                      Get.delete<SelectLocationController>();
                    }

                    final selectedLocation = await context.push<LocationData?>(
                      AppConstants.selectLocationRoute,
                      extra: isMetroMode,
                    );

                    if (selectedLocation != null &&
                        selectedLocation.name.trim().isNotEmpty) {
                      controller.setLocation(
                        selectedLocation.name.trim(),
                        lat: selectedLocation.latitude,
                        lng: selectedLocation.longitude,
                      );
                    } else {
                      controller.setLocation(
                        previousLocation,
                        lat: previousLat != 0.0 ? previousLat : null,
                        lng: previousLng != 0.0 ? previousLng : null,
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sizer.w(10),
                      vertical: sizer.h(4),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,

                      borderRadius: BorderRadius.circular(sizer.w(8)),
                      border: Border.all(color: AppColors.white2, width: 1),
                    ),
                    child: AppText(
                      text: AppStrings.select(context),
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
