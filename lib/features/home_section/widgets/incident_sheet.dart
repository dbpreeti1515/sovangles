import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/home_section/widgets/create_incident_report.dart';
import 'package:sovangels/features/home_section/widgets/incident_card.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/geocoding_helper.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/route_report_model.dart';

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

class InsidentBottomSheet {
  static void incidentSheet(
    BuildContext context, {
    required List<RouteReportData> routeReportData,
    required LatLng position,
    VoidCallback? onReportSubmitted,
  }) {
    final sizer = AppSizer(context);
    final controller = Get.put(IncidentSheetController());
    controller.updateRouteReportIncidents(routeReportData);
    // controller.locationName.value = address;
    controller.incidentTags.value =
        routeReportData.first.incidentType?.map((e) => e.name ?? '').toList() ??
        [];

    // Format time from first route report data
    if (routeReportData.isNotEmpty && routeReportData.first.createdAt != null) {
      try {
        final dateTime = DateTime.parse(
          routeReportData.first.createdAt!,
        ).toLocal();
        // Get current locale from LanguageController or use context locale
        String locale = 'en';
        try {
          if (Get.isRegistered<LanguageController>()) {
            final languageController = Get.find<LanguageController>();
            locale = languageController.appLocale.value.languageCode;
          } else {
            locale = Localizations.localeOf(context).languageCode;
          }
        } catch (e) {
          locale = 'en';
        }
        routeReportData.first.createdAt = timeago.format(
          dateTime,
          locale: locale,
        );
      } catch (e) {
        controller.timeAgo.value = 'just now';
      }
    } else {
      controller.timeAgo.value = 'just now';
    }

    final profileController = Get.find<CurrentUserController>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(20))),
      ),
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: sizer.h(700)),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white1,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(sizer.w(20)),
                topRight: Radius.circular(sizer.w(20)),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withAlpha((0.1 * 255).round()),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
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
                                  borderRadius: BorderRadius.circular(
                                    sizer.w(14),
                                  ),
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
                        SizedBox(height: sizer.h(4)),
                        FutureBuilder<AddressResult>(
                          future: getAddressFromLatLng(
                            latitude: position.latitude,
                            longitude: position.longitude,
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
                        SizedBox(height: sizer.h(15)),
                        Obx(
                          () => SizedBox(
                            height: sizer.h(30),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: controller.incidentTags
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                    final tag = entry.value;
                                    return Container(
                                      margin: EdgeInsets.only(
                                        right: sizer.w(8),
                                      ),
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
                                  })
                                  .toList(),
                            ),
                          ),
                        ),
                        SizedBox(height: sizer.h(20)),
                      ],
                    ),
                  ),

                  // Incident reports list
                  Expanded(
                    child: Obx(
                      () => ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
                        itemCount: controller.incidents.length,
                        itemBuilder: (context, index) {
                          final incident = controller.incidents[index];
                          return buildIncidentCard(
                            context,
                            sizer: sizer,
                            controller: controller,
                            incident: incident,
                            index: index,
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
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppButton(
                          onPressed:
                              profileController
                                      .userOverviewModel
                                      .value
                                      ?.identityVerification
                                      ?.status ==
                                  'approved'
                              ? () {
                                  context.pop();
                                  CreateIncidentReport.createIncidentReport(
                                    context,
                                    onReportSubmitted: onReportSubmitted,
                                    position: LatLng(
                                      position.latitude,
                                      position.longitude,
                                    ),
                                  );
                                }
                              : () {
                                  context.push(
                                    AppConstants.verifyIdScreen,
                                    extra: "Profile_Flow",
                                  );
                                },

                          width: double.infinity,
                          height: sizer.h(48),
                          text: AppStrings.createIncidentReport(context),
                          textColor: AppColors.white,
                          color: AppColors.goldenAmber,
                          borderRadius: sizer.w(12),
                        ),
                        SizedBox(height: sizer.h(9)),
                        Obx(
                          () => AppText(
                            text:
                                profileController
                                        .userOverviewModel
                                        .value
                                        ?.identityVerification
                                        ?.status ==
                                    'approved'
                                ? AppStrings.idVerified(context)
                                : AppStrings.idNotVerifiedPleaseVerifyFirst(
                                    context,
                                  ),
                            fontSize: sizer.w(12),
                            fontWeight: FontWeight.w500,
                            color:
                                profileController
                                        .userOverviewModel
                                        .value
                                        ?.identityVerification
                                        ?.status ==
                                    'approved'
                                ? AppColors.green
                                : AppColors.goldenAmber3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
