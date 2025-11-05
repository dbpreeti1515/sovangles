import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/home_section/widgets/incident_card.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/views/widgets/description_field.dart';
import 'package:sovangels/features/report_section/views/widgets/incident_type_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/photo_evidence_picker.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

// Incident data model
class IncidentReport {
  final String userName;
  final String profileImageUrl;
  final String incidentType;
  final String comment;
  final String? imageUrl;
  final String timestamp;

  IncidentReport({
    required this.userName,
    required this.profileImageUrl,
    required this.incidentType,
    required this.comment,
    this.imageUrl,
    required this.timestamp,
  });
}

Widget incidentSheet(BuildContext context) {
  final sizer = AppSizer(context);
  final controller = Get.put(IncidentSheetController());
  final ReportsController reportsController = Get.put(ReportsController());

  return SafeArea(
    child: DraggableScrollableSheet(
      minChildSize: 0.77,
      initialChildSize: 0.77,
      maxChildSize: 0.77,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(sizer.w(20)),
              topRight: Radius.circular(sizer.w(20)),
            ),
          ),
          child: Column(
            children: [
              // Top section with time ago and close button
              Padding(
                padding: EdgeInsets.all(sizer.w(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Obx(
                          () => Container(
                            height: sizer.h(28),
                            padding: EdgeInsets.symmetric(
                              horizontal: sizer.w(12),
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightWhite,
                              borderRadius: BorderRadius.circular(sizer.w(14)),
                            ),
                            child: Center(
                              child: AppText(
                                text: controller.timeAgo.value,
                                fontSize: sizer.w(12),
                                fontWeight: FontWeight.w500,
                                color: AppColors.greyText4,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.delete<IncidentSheetController>();
                            context.pop();
                          },
                          child: Icon(
                            CupertinoIcons.xmark_circle,
                            size: sizer.w(24),
                            color: AppColors.grey1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: sizer.h(15)),
                    // Category tags row - horizontally scrollable
                    Obx(
                      () => SizedBox(
                        height: sizer.h(30),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: controller.incidentTags.asMap().entries.map(
                            (entry) {
                              final tag = entry.value;
                              return Container(
                                margin: EdgeInsets.only(right: sizer.w(8)),
                                padding: EdgeInsets.symmetric(
                                  horizontal: sizer.w(12),
                                  vertical: sizer.h(6),
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lightRed,
                                  borderRadius: BorderRadius.circular(
                                    sizer.w(14),
                                  ),
                                ),
                                child: Center(
                                  child: AppText(
                                    text: tag,
                                    fontSize: sizer.w(12),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.red,
                                  ),
                                ),
                              );
                            },
                          ).toList(),
                        ),
                      ),
                    ),
                    SizedBox(height: sizer.h(20)),
                    // Location title
                    Obx(
                      () => AppText(
                        text: controller.locationName.value,
                        fontSize: sizer.w(22),
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    SizedBox(height: sizer.h(4)),
                    // Location address
                    Obx(
                      () => AppText(
                        text: controller.locationAddress.value,
                        fontSize: sizer.w(13),
                        fontWeight: FontWeight.w400,
                        color: AppColors.greyText3,
                      ),
                    ),
                  ],
                ),
              ),

              // Incident reports list
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
                    itemCount: controller.incidents.length,
                    itemBuilder: (context, index) {
                      final incident = controller.incidents[index];
                      return buildIncidentCard(
                        context,
                        sizer,
                        controller,
                        incident,
                        index,
                      );
                    },
                  ),
                ),
              ),

              // Bottom section with button and warning
              Padding(
                padding: EdgeInsets.fromLTRB(
                  sizer.w(16),
                  sizer.h(16),
                  sizer.w(16),
                  sizer.h(23),
                ),
                child: Column(
                  children: [
                    AppButton(
                      onPressed: () {
                        // another Bottom sheet
                        showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          builder: (context) => SafeArea(
                            child: Container(
                              height: sizer.h(700),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(sizer.w(20)),
                                  topRight: Radius.circular(sizer.w(20)),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(sizer.w(16)),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            AppText(
                                              text: 'Create Report',
                                              fontSize: sizer.w(13),
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.grey1,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                context.pop();
                                              },
                                              child: Icon(
                                                CupertinoIcons.xmark_circle,
                                                size: sizer.w(24),
                                                color: AppColors.grey1,
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Location title
                                        Obx(
                                          () => AppText(
                                            text: controller.locationName.value,
                                            fontSize: sizer.w(22),
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.black,
                                          ),
                                        ),
                                        SizedBox(height: sizer.h(4)),
                                        // Location address
                                        Obx(
                                          () => AppText(
                                            text: controller
                                                .locationAddress
                                                .value,
                                            fontSize: sizer.w(13),
                                            fontWeight: FontWeight.w400,
                                            color: AppColors.greyText3,
                                          ),
                                        ),
                                        SizedBox(height: sizer.h(12)),
                                        DescriptionField(
                                          controller: reportsController,
                                          sizer: sizer,
                                        ),
                                        SizedBox(height: sizer.h(12)),
                                        PhotoEvidencePicker(sizer: sizer),
                                        SizedBox(height: sizer.h(12)),
                                        AppText(
                                          text: AppStrings.incidentType,
                                          fontSize: sizer.w(14),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        SizedBox(height: sizer.h(4)),
                                        Wrap(
                                          spacing: sizer.w(4),
                                          runSpacing: sizer.w(4),
                                          children: [
                                            IncidentTypeChip(
                                              label: AppStrings.harassment,
                                              iconText: '😣',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.theftRobbery,
                                              iconText: '💰',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.suspicious,
                                              iconText: '🕵️‍♂️',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.verbalAbuse,
                                              iconText: '🗣️',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.intimidation,
                                              iconText: '😓',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.physicalAssault,
                                              iconText: '👊',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings
                                                  .poorLightingDarkArea,
                                              iconText: '🔦',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label:
                                                  AppStrings.stalkingFollowing,
                                              iconText: '👀',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                            IncidentTypeChip(
                                              label: AppStrings.other,
                                              iconText: '❓',
                                              controller: reportsController,
                                              sizer: sizer,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: sizer.h(10)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: sizer.h(8)),
                                  Align(
                                    alignment: Alignment.center,
                                    child: AppButton(
                                      text: AppStrings.post,
                                      onPressed: () {
                                        reportsController.submitReport();
                                        AppBottomSheet.showDeleteAccountBottomSheet(
                                          context,
                                          imageUrl: AppSvgs.tickIcon,
                                          title: 'Thank you for reporting!',
                                          message:
                                              'Your input makes Sovangels stronger. Stay safe!',
                                          isButtons: false,
                                        );
                                        // showReportSubmittedBottomSheet(context, sizer);
                                      },
                                      color: AppColors.goldenAmber,
                                      textColor: AppColors.white,
                                      fontSize: sizer.w(16),
                                      fontWeight: FontWeight.w600,
                                      borderRadius: sizer.w(12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      width: double.infinity,
                      height: sizer.h(48),
                      text: 'Create incident report',
                      textColor: AppColors.white,
                      color: AppColors.goldenAmber,
                      borderRadius: sizer.w(12),
                    ),
                    SizedBox(height: sizer.h(9)),
                    ReusableButton(
                      onTap: () {},
                      height: sizer.h(24),
                      width: sizer.w(240),
                      text: 'ID not verified. Please verify first. ',
                      textColor: AppColors.goldenAmber3,
                      fontSize: sizer.w(12),
                      buttonColor: AppColors.goldenAmber3.withValues(
                        alpha: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
