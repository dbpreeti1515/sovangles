import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/image_view/image_view.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../models/route_report_model.dart';
import '../models/get_report_detail_model.dart';

// Helper functions to extract data from either type
String? _getUserName(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.user?.fullName;
  } else if (incident is ReportDetailData) {
    return incident.user?.fullName;
  }
  return null;
}

String? _getProfilePicture(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.user?.profilePicture;
  } else if (incident is ReportDetailData) {
    return incident.user?.profilePicture;
  }
  return null;
}

List<dynamic>? _getIncidentTypes(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.incidentType;
  } else if (incident is ReportDetailData) {
    return incident.incidentType;
  }
  return null;
}

String? _getDescription(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.description;
  } else if (incident is ReportDetailData) {
    return incident.description;
  }
  return null;
}

List<String>? _getPhotoEvidence(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.photoEvidence;
  } else if (incident is ReportDetailData) {
    return incident.photoEvidence;
  }
  return null;
}

String? _getCreatedAt(dynamic incident) {
  if (incident is RouteReportData) {
    return incident.createdAt;
  } else if (incident is ReportDetailData) {
    return incident.createdAt;
  }
  return null;
}

String? _getIncidentTypeName(dynamic incidentType) {
  // Both RouteReportModel.IncidentType and GetReportDetailModel.IncidentType
  // have the same structure, so we can access the name property directly
  try {
    return incidentType?.name as String?;
  } catch (e) {
    return null;
  }
}

Widget buildIncidentCard(
  BuildContext context, {
  required AppSizer sizer,
  required IncidentSheetController controller,
  required dynamic incident,
  required int index,
}) {
  final String reportId = incident.sId ?? '';

  return Container(
    margin: EdgeInsets.only(bottom: sizer.h(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // ---------------- Profile ----------------
            Container(
              width: sizer.w(40),
              height: sizer.w(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.grey2,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(sizer.w(20)),
                child: Icon(
                  Icons.person,
                  size: sizer.w(24),
                  color: AppColors.greyText3,
                ),
                // _getProfilePicture(incident) != null &&
                //     _getProfilePicture(incident)!.isNotEmpty
                // ? CacheImage(
                //     image: _getProfilePicture(incident)!,
                //     width: sizer.w(40),
                //     height: sizer.w(40),
                //     fit: BoxFit.cover,
                //     errorWidget: Icon(
                //       Icons.person,
                //       size: sizer.w(24),
                //       color: AppColors.greyText3,
                //     ),
                //   )
                // : Icon(
                //     Icons.person,
                //     size: sizer.w(24),
                //     color: AppColors.greyText3,
                //   ),
              ),
            ),

            SizedBox(width: sizer.w(12)),

            // ---------------- User Name ----------------
            Expanded(
              child: AppText(
                // text: _getUserName(incident) ?? 'Unknown User',
                text: 'Unknown User',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.grey1,
              ),
            ),

            // ---------------- Like / Dislike ----------------
            Obx(
              () => Row(
                children: [
                  /// 👍 LIKE
                  GestureDetector(
                    onTap: () => controller.toggleLike(incident), // ✅ FIXED
                    child: Container(
                      width: sizer.w(35),
                      height: sizer.w(35),
                      decoration: BoxDecoration(
                        color: controller.isLiked(reportId)
                            ? AppColors.goldenAmber
                            : Colors.transparent,
                        border: controller.isLiked(reportId)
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
                        color: controller.isLiked(reportId)
                            ? AppColors.white
                            : AppColors.black,
                      ),
                    ),
                  ),

                  SizedBox(width: sizer.w(8)),

                  /// 👎 DISLIKE
                  GestureDetector(
                    onTap: () => controller.toggleDislike(incident), // ✅ FIXED
                    child: Container(
                      width: sizer.w(35),
                      height: sizer.w(35),
                      decoration: BoxDecoration(
                        color: controller.isDisliked(reportId)
                            ? AppColors.goldenAmber
                            : Colors.transparent,
                        border: controller.isDisliked(reportId)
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
                        color: controller.isDisliked(reportId)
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
        (_getIncidentTypes(incident) != null &&
                _getIncidentTypes(incident)!.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(sizer.w(14)),
                child: SizedBox(
                  height: sizer.h(30),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _getIncidentTypes(incident)!.length,
                    itemBuilder: (context, typeIndex) {
                      final incidentType = _getIncidentTypes(
                        incident,
                      )![typeIndex];
                      return Container(
                        margin: EdgeInsets.only(
                          right:
                              typeIndex <
                                  _getIncidentTypes(incident)!.length - 1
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
                          text: _getIncidentTypeName(incidentType) ?? '',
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
                text: _getDescription(incident) ?? '',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w400,
                color: AppColors.black,
                maxLines: 10,
              ),
              if (_getPhotoEvidence(incident) != null &&
                  _getPhotoEvidence(incident)!.isNotEmpty) ...[
                SizedBox(height: sizer.h(12)),
                SizedBox(
                  height: sizer.h(74),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _getPhotoEvidence(incident)?.length ?? 0,
                    itemBuilder: (context, imageIndex) {
                      final photoEvidence = _getPhotoEvidence(incident);
                      return GestureDetector(
                        onTap: () {
                          if (photoEvidence != null &&
                              photoEvidence.isNotEmpty) {
                            ImageView.showImageGallery(
                              context: context,
                              images: photoEvidence
                                  .where((url) => url.isNotEmpty)
                                  .toList(),
                              initialIndex: imageIndex,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            right: imageIndex < (photoEvidence?.length ?? 0) - 1
                                ? sizer.w(8)
                                : 0,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(sizer.w(8)),
                            child: Image.network(
                              photoEvidence?[imageIndex] ?? '',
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
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: ShaderMask(
                                        shaderCallback: (rect) {
                                          return LinearGradient(
                                            colors: [
                                              AppColors.greyText4,
                                              AppColors.grey2,
                                              AppColors.greyText4,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            stops: const [0.0, 0.5, 1.0],
                                          ).createShader(rect);
                                        },
                                        blendMode: BlendMode.srcATop,
                                        child: Container(
                                          width: sizer.w(110),
                                          height: sizer.h(74),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.grey2,
                                                AppColors.greyText4,
                                                AppColors.grey2,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                          ),
                                        ),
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
                  text: _formatTime(context, _getCreatedAt(incident)),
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
