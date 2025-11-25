import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/views/widgets/incident_type_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/location_selector.dart';
import 'package:sovangels/features/report_section/views/widgets/metro_location_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/description_field.dart';
import 'package:sovangels/features/report_section/views/widgets/photo_evidence_picker.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class MetroStationIncidentForm extends StatelessWidget {
  final ReportsController controller;
  final AppSizer sizer;

  const MetroStationIncidentForm({
    super.key,
    required this.controller,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(sizer.w(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: sizer.w(20)),
              SizedBox(width: sizer.w(8)),
              AppText(
                text: AppStrings.metroStationIncident(context),
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.shelterBlack,
              ),
            ],
          ),
          SizedBox(height: sizer.w(13)),
          LocationSelector(
            controller: controller,
            sizer: sizer,
            isMetroMode: true,
          ),
          SizedBox(height: sizer.w(13)),
          AppText(
            text: AppStrings.incidentType(context),
            fontSize: sizer.w(14),
            fontWeight: FontWeight.w500,
          ),
          SizedBox(height: sizer.h(4)),
          Wrap(
            spacing: sizer.w(12),
            runSpacing: sizer.h(12),
            children: [
              MetroLocationChip(
                label: AppStrings.platform(context),
                controller: controller,
                sizer: sizer,
              ),
              MetroLocationChip(
                label: AppStrings.entranceExit(context),
                controller: controller,
                sizer: sizer,
              ),
              MetroLocationChip(
                label: AppStrings.insideTheTrain(context),
                controller: controller,
                sizer: sizer,
              ),
              MetroLocationChip(
                label: AppStrings.stairs(context),
                controller: controller,
                sizer: sizer,
              ),
            ],
          ),
          SizedBox(height: sizer.h(13)),
          AppText(
            text: AppStrings.incidentType(context),
            fontSize: sizer.w(14),
            fontWeight: FontWeight.w500,
          ),
          SizedBox(height: sizer.h(4)),
          Wrap(
            spacing: sizer.w(4),
            runSpacing: sizer.w(4),
            children: [
              IncidentTypeChip(
                label: AppStrings.harassment(context),
                iconText: '😣',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.theftRobbery(context),
                iconText: '💰',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.suspicious(context),
                iconText: '🕵️‍♂️',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.verbalAbuse(context),
                iconText: '🗣️',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.intimidation(context),
                iconText: '😓',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.physicalAssault(context),
                iconText: '👊',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.poorLightingDarkArea(context),
                iconText: '🔦',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.stalkingFollowing(context),
                iconText: '👀',
                controller: controller,
                sizer: sizer,
              ),
              IncidentTypeChip(
                label: AppStrings.other(context),
                iconText: '❓',
                controller: controller,
                sizer: sizer,
              ),
            ],
          ),
          SizedBox(height: sizer.h(20)),
          DescriptionField(controller: controller, sizer: sizer),
          SizedBox(height: sizer.h(13)),
          PhotoEvidencePicker(
            sizer: sizer,
            controller: controller,
            selectedImages: controller.selectedMetroStationImages,
            category: ReportCategory.metro,
          ),
          SizedBox(height: sizer.w(16)),
          AppButton(
            text: AppStrings.post(context),
            onPressed: () {
              final controller = Get.find<BottomBarController>();
              AppBottomSheet.showCustomBottomSheet(
                context,
                imageUrl: AppSvgs.tickIcon,
                title: AppStrings.thankYouForReporting(context),
                message: AppStrings.yourInputMakesSovangelsStrongerStaySafe(
                  context,
                ),
                isButtons: false,
              );

              Future.delayed(const Duration(seconds: 1), () {
                controller.changeTab(0);
              });
            },
            color: AppColors.goldenAmber,
            textColor: AppColors.white,
            fontSize: sizer.w(16),
            fontWeight: FontWeight.w600,
            height: sizer.h(42),
            borderRadius: sizer.w(12),
          ),
        ],
      ),
    );
  }
}
