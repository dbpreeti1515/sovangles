import 'package:flutter/material.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/image_view/image_view.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../models/route_report_model.dart';

Widget buildIncidentCard(
  BuildContext context, {
  required AppSizer sizer,
  required IncidentSheetController controller,
  required RouteReportData incident,
  required int index,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: sizer.h(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: sizer.w(40),
              height: sizer.w(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.grey2,
                image:
                    (incident.user?.profilePicture != null &&
                        incident.user!.profilePicture!.isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(incident.user!.profilePicture!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child:
                  (incident.user?.profilePicture == null ||
                      incident.user!.profilePicture!.isEmpty)
                  ? Icon(
                      Icons.person,
                      size: sizer.w(24),
                      color: AppColors.greyText3,
                    )
                  : null,
            ),
            SizedBox(width: sizer.w(12)),
            // User name
            Expanded(
              child: AppText(
                text: incident.user?.fullName ?? 'Unknown User',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.grey1,
              ),
            ),
            // Like/Dislike buttons
            Obx(
              () => Row(
                children: [
                  GestureDetector(
                    onTap: () => controller.toggleLike(index),
                    child: Container(
                      width: sizer.w(35),
                      height: sizer.w(35),
                      decoration: BoxDecoration(
                        color: controller.isLiked(index)
                            ? AppColors.goldenAmber
                            : Colors.transparent,
                        border: controller.isLiked(index)
                            ? null
                            : Border.all(
                                color: AppColors.borderColor2,
                                width: 1,
                              ),
                        borderRadius: BorderRadius.circular(sizer.w(10)),
                      ),
                      child: Icon(
                        Icons.thumb_up_outlined,
                        size: sizer.w(16),
                        color: controller.isLiked(index)
                            ? AppColors.white
                            : AppColors.black,
                      ),
                    ),
                  ),
                  SizedBox(width: sizer.w(8)),
                  GestureDetector(
                    onTap: () => controller.toggleDislike(index),
                    child: Container(
                      width: sizer.w(35),
                      height: sizer.w(35),
                      decoration: BoxDecoration(
                        color: controller.isDisliked(index)
                            ? AppColors.goldenAmber
                            : Colors.transparent,
                        border: controller.isDisliked(index)
                            ? null
                            : Border.all(
                                color: AppColors.borderColor2,
                                width: 1,
                              ),
                        borderRadius: BorderRadius.circular(sizer.w(10)),
                      ),
                      child: Icon(
                        Icons.thumb_down_outlined,
                        size: sizer.w(16),
                        color: controller.isDisliked(index)
                            ? AppColors.white
                            : AppColors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: sizer.h(8)),
        // Incident type tags - ListView with clip
        (incident.incidentType != null && incident.incidentType!.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(sizer.w(14)),
                child: SizedBox(
                  height: sizer.h(30),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: incident.incidentType!.length,
                    itemBuilder: (context, typeIndex) {
                      final incidentType = incident.incidentType![typeIndex];
                      return Container(
                        margin: EdgeInsets.only(
                          right: typeIndex < incident.incidentType!.length - 1
                              ? sizer.w(8)
                              : 0,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: sizer.w(12),
                          vertical: sizer.h(6),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightRed, // Light pink
                          borderRadius: BorderRadius.circular(sizer.w(14)),
                        ),
                        child: AppText(
                          text: incidentType.name ?? '',
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w600,
                          color: AppColors.red,
                        ),
                      );
                    },
                  ),
                ),
              )
            : SizedBox.shrink(),
        SizedBox(height: sizer.h(8)),
        // Incident description box
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(sizer.w(12)),
          decoration: BoxDecoration(
            color: AppColors.greyContainer,
            borderRadius: BorderRadius.circular(sizer.w(12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: incident.description ?? '',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w400,
                color: AppColors.black,
                maxLines: 10,
              ),
              if (incident.photoEvidence != null &&
                  incident.photoEvidence!.isNotEmpty) ...[
                SizedBox(height: sizer.h(12)),
                SizedBox(
                  height: sizer.h(74),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: incident.photoEvidence?.length ?? 0,
                    itemBuilder: (context, imageIndex) {
                      return GestureDetector(
                        onTap: () {
                          if (incident.photoEvidence != null &&
                              incident.photoEvidence!.isNotEmpty) {
                            ImageView.showImageGallery(
                              context: context,
                              images: incident.photoEvidence!
                                  .where((url) => url.isNotEmpty)
                                  .toList(),
                              initialIndex: imageIndex,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            right:
                                imageIndex <
                                    (incident.photoEvidence?.length ?? 0) - 1
                                ? sizer.w(8)
                                : 0,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(sizer.w(8)),
                            child: Image.network(
                              incident.photoEvidence?[imageIndex] ?? '',
                              width: sizer.w(110),
                              height: sizer.h(74),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: sizer.w(110),
                                  height: sizer.h(74),
                                  color: AppColors.grey2,
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: AppColors.greyText3,
                                    size: sizer.w(24),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              SizedBox(height: sizer.h(8)),
              // Timestamp
              Align(
                alignment: Alignment.centerRight,
                child: AppText(
                  text: _formatTime(context, incident.createdAt),
                  fontSize: sizer.w(11),
                  fontWeight: FontWeight.w400,
                  color: AppColors.grey1,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String _formatTime(BuildContext context, String? createdAt) {
  if (createdAt == null || createdAt.isEmpty) {
    return '';
  }

  try {
    final dateTime = DateTime.parse(createdAt).toLocal();
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    // If less than 1 minute, show "just now"
    if (difference.inMinutes < 1) {
      return 'just now';
    }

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
      // Fallback to 'en' if locale detection fails
      locale = 'en';
    }

    // Use timeago for relative time formatting with current locale
    return timeago.format(dateTime, locale: locale);
  } catch (e) {
    // If parsing fails, return the original string
    return createdAt;
  }
}
