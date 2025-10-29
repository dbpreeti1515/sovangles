import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/core/utils/app_button.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/controllers/reports_controller.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReportsController controller = Get.put(ReportsController());
    AppSizer sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Fixed Header Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                sizer.w(21),
                sizer.w(20),
                sizer.w(21),
                sizer.w(16),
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
              child: Column(
                children: [
                  // Title
                  AppText(
                    text: AppStrings.reportSafetyIncident,
                    fontSize: sizer.w(20),
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                  SizedBox(height: sizer.h(8)),
                  // Subtitle
                  AppText(
                    text: AppStrings.trackYourContributionsAndSafetyImpact,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w400,
                    color: AppColors.grey1,
                  ),
                  SizedBox(height: sizer.h(16)),
                  // Segmented Control
                  Obx(
                    () => Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.settingTabBarColor,
                        borderRadius: BorderRadius.circular(sizer.w(20)),
                      ),
                      child: Row(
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
                                    text: AppStrings.generalArea,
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
                                    text: AppStrings.metroStation,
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

            // Scrollable Main Content Area
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(sizer.w(20)),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(sizer.w(10)),
                      border: Border.all(color: AppColors.white2, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(sizer.w(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Incident Report Header
                          Obx(
                            () => Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: sizer.w(20),
                                ),
                                SizedBox(width: sizer.w(8)),
                                AppText(
                                  text: controller.selectedTab == 0
                                      ? AppStrings.generalIncidentReport
                                      : 'Metro Station Incident',
                                  fontSize: sizer.w(14),
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.shelterBlack,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: sizer.w(13)),

                          // Location Input Section
                          AppText(
                            text: AppStrings.description,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.w(4)),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.grey2,
                              borderRadius: BorderRadius.circular(sizer.w(12)),
                              border: Border.all(
                                color: AppColors.white2,
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: sizer.w(20),
                                vertical: sizer.w(16),
                              ),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    AppSvgs.locationOnIcon,
                                    width: sizer.w(24),
                                  ),
                                  SizedBox(width: sizer.w(8)),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Obx(() {
                                          final location =
                                              controller.location.value;
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AppText(
                                                text: location.isEmpty
                                                    ? AppStrings.addLocation
                                                    : location,
                                                fontSize: sizer.w(14),
                                                fontWeight: FontWeight.w600,
                                                color: location.isEmpty
                                                    ? AppColors.grey1
                                                    : AppColors.black,
                                              ),
                                              if (location.isEmpty)
                                                AppText(
                                                  text: AppStrings
                                                      .selectLocationForReport,
                                                  fontSize: sizer.w(12),
                                                  fontWeight: FontWeight.w400,
                                                  color: AppColors.grey1,
                                                ),
                                            ],
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: sizer.w(10),
                                      vertical: sizer.h(4),
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(
                                        sizer.w(8),
                                      ),
                                      border: Border.all(
                                        color: AppColors.white2,
                                        width: 1,
                                      ),
                                    ),
                                    child: AppText(
                                      text: AppStrings.select,
                                      fontSize: sizer.w(14),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(20)),

                          // Description Text Area
                          AppText(
                            text: AppStrings.description,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.w(4)),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(sizer.w(12)),
                              border: Border.all(
                                color: AppColors.white2,
                                width: 1,
                              ),
                            ),
                            child: TextField(
                              minLines: 3,
                              maxLines: 5,
                              controller: TextEditingController(
                                text: controller.description.value,
                              ),
                              onChanged: (value) =>
                                  controller.setDescription(value),
                              style: TextStyle(
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    AppStrings.provideDetailsAboutWhatHappened,
                                hintStyle: TextStyle(
                                  fontSize: sizer.w(14),
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.grey1,
                                ),
                                contentPadding: EdgeInsets.all(sizer.w(16)),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(13)),

                          // Photo Evidence Section
                          AppText(
                            text: AppStrings.photoEvidenceOptional,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                          SizedBox(height: sizer.w(4)),
                          Obx(() {
                            final imagePath =
                                controller.selectedImagePath.value;
                            return GestureDetector(
                              onTap: () {
                                // TODO: Implement image picker
                              },
                              child: Container(
                                width: double.infinity,
                                height: sizer.w(94),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(
                                    sizer.w(12),
                                  ),
                                  border: Border.all(
                                    color: AppColors.white2,
                                    width: 2,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: imagePath.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          sizer.w(12),
                                        ),
                                        child: Image.asset(
                                          imagePath,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.camera_enhance_rounded,
                                            size: sizer.w(21),
                                            color: AppColors.grey1,
                                          ),
                                          SizedBox(width: sizer.w(6)),
                                          AppText(
                                            text: AppStrings.addPhotoOfIncident,
                                            fontSize: sizer.w(14),
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.grey1,
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          }),
                          SizedBox(height: sizer.w(13)),

                          // Incident Type Section
                          AppText(
                            text: AppStrings.incidentType,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: sizer.h(12)),
                          Obx(() {
                            // Access the observable variable to ensure proper GetX usage
                            controller
                                .selectedIncidentTypes
                                .length; // Access to trigger reactivity
                            return Wrap(
                              spacing: sizer.w(12),
                              runSpacing: sizer.h(12),
                              children: [
                                _buildIncidentTypeChip(
                                  AppStrings.harassment,
                                  Icons.person_off_outlined,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.theftRobbery,
                                  Icons.wallet_outlined,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.suspicious,
                                  Icons.search_outlined,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.verbalAbuse,
                                  Icons.chat_bubble_outline,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.intimidation,
                                  Icons.sentiment_very_dissatisfied_outlined,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.physicalAssault,
                                  Icons.people_outline,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.poorLightingDarkArea,
                                  Icons.lightbulb_outline,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.discrimination,
                                  Icons.group_outlined,
                                  controller,
                                  sizer,
                                ),
                                _buildIncidentTypeChip(
                                  AppStrings.stalkingFollowing,
                                  Icons.person_add_disabled_outlined,
                                  controller,
                                  sizer,
                                ),
                              ],
                            );
                          }),

                          // Metro Station Specific Fields
                          Obx(() {
                            if (controller.selectedTab == 1) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: sizer.h(20)),

                                  // Location within Station
                                  AppText(
                                    text: 'Incident Type',
                                    fontSize: sizer.w(14),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  SizedBox(height: sizer.h(12)),
                                  Wrap(
                                    spacing: sizer.w(12),
                                    runSpacing: sizer.h(12),
                                    children: [
                                      _buildMetroLocationChip(
                                        'Platform',
                                        controller,
                                        sizer,
                                      ),
                                      _buildMetroLocationChip(
                                        'Entrance / Exit',
                                        controller,
                                        sizer,
                                      ),
                                      _buildMetroLocationChip(
                                        'Inside the Train',
                                        controller,
                                        sizer,
                                      ),
                                      _buildMetroLocationChip(
                                        'Stairs',
                                        controller,
                                        sizer,
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: sizer.h(20)),

                                  // Severity Level
                                  AppText(
                                    text: 'Severity Level',
                                    fontSize: sizer.w(14),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  SizedBox(height: sizer.h(12)),
                                  Obx(
                                    () => Column(
                                      children: [
                                        Slider(
                                          value: controller.severityLevel.value,
                                          min: 0,
                                          max: 2,
                                          divisions: 2,
                                          activeColor: AppColors.goldenAmber,
                                          inactiveColor: AppColors.grey2,
                                          onChanged: (value) => controller
                                              .setSeverityLevel(value),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            AppText(
                                              text: 'Very Low',
                                              fontSize: sizer.w(12),
                                              fontWeight: FontWeight.w400,
                                              color:
                                                  controller
                                                          .severityLevel
                                                          .value ==
                                                      0
                                                  ? AppColors.goldenAmber
                                                  : AppColors.grey1,
                                            ),
                                            AppText(
                                              text: 'Normal',
                                              fontSize: sizer.w(12),
                                              fontWeight: FontWeight.w400,
                                              color:
                                                  controller
                                                          .severityLevel
                                                          .value ==
                                                      1
                                                  ? AppColors.goldenAmber
                                                  : AppColors.grey1,
                                            ),
                                            AppText(
                                              text: 'Critical',
                                              fontSize: sizer.w(12),
                                              fontWeight: FontWeight.w400,
                                              color:
                                                  controller
                                                          .severityLevel
                                                          .value ==
                                                      2
                                                  ? AppColors.goldenAmber
                                                  : AppColors.grey1,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: sizer.h(20)),
                                ],
                              );
                            }
                            return SizedBox.shrink();
                          }),

                          // Post Button
                          AppButton(
                            text: AppStrings.post,
                            onPressed: controller.submitReport,
                            color: AppColors.goldenAmber,
                            textColor: AppColors.white,
                            fontSize: sizer.w(16),
                            fontWeight: FontWeight.w600,
                            height: sizer.h(50),
                            borderRadius: sizer.w(12),
                          ),
                          SizedBox(height: sizer.h(16)),

                          // Anonymous & Secure Info Box
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(sizer.w(16)),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(sizer.w(12)),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: sizer.w(20),
                                      height: sizer.h(20),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: sizer.w(8)),
                                    AppText(
                                      text: AppStrings.anonymousAndSecure,
                                      fontSize: sizer.w(14),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade700,
                                    ),
                                  ],
                                ),
                                SizedBox(height: sizer.h(8)),
                                Padding(
                                  padding: EdgeInsets.only(left: sizer.w(28)),
                                  child: AppText(
                                    text: AppStrings.anonymousAndSecureDesc,
                                    fontSize: sizer.w(12),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.green.shade700,
                                    maxLines: 3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncidentTypeChip(
    String label,
    IconData icon,
    ReportsController controller,
    AppSizer sizer,
  ) {
    return Obx(() {
      final isSelected = controller.isIncidentTypeSelected(label);
      return GestureDetector(
        onTap: () => controller.toggleIncidentType(label),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(12),
            vertical: sizer.h(10),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.goldenAmber.withOpacity(0.2)
                : AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(12)),
            border: Border.all(
              color: isSelected ? AppColors.goldenAmber : AppColors.white2,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: sizer.w(18),
                color: isSelected ? AppColors.goldenAmber : AppColors.grey1,
              ),
              SizedBox(width: sizer.w(6)),
              Flexible(
                child: AppText(
                  text: label,
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.goldenAmber : AppColors.grey1,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildMetroLocationChip(
    String label,
    ReportsController controller,
    AppSizer sizer,
  ) {
    return Obx(() {
      final isSelected = controller.isMetroLocationSelected(label);
      return GestureDetector(
        onTap: () => controller.toggleMetroLocation(label),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(16),
            vertical: sizer.h(12),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.goldenAmber.withOpacity(0.2)
                : AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(12)),
            border: Border.all(
              color: isSelected ? AppColors.goldenAmber : AppColors.white2,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: AppText(
            text: label,
            fontSize: sizer.w(14),
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.goldenAmber : AppColors.grey1,
          ),
        ),
      );
    });
  }
}
