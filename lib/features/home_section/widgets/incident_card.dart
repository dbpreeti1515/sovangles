import 'package:flutter/material.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:get/get.dart';

Widget buildIncidentCard(
  BuildContext context, {
  required AppSizer sizer,
  required IncidentSheetController controller,
  required IncidentReport incident,
  required int index,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: sizer.h(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User info row
        Row(
          children: [
            // Profile picture
            Container(
              width: sizer.w(40),
              height: sizer.w(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.grey2,
                image: incident.profileImageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(incident.profileImageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: incident.profileImageUrl.isEmpty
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
                text: incident.userName,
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
        // Incident type tag
        controller.incidentTags[1] == incident.incidentType
            ? Container(
                padding: EdgeInsets.symmetric(
                  horizontal: sizer.w(12),
                  vertical: sizer.h(6),
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightRed, // Light pink
                  borderRadius: BorderRadius.circular(sizer.w(14)),
                ),
                child: AppText(
                  text: incident.incidentType,
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w600,
                  color: AppColors.red,
                ),
              )
            : SizedBox.shrink(),
        SizedBox(height: sizer.h(4)),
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
                text: incident.comment,
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w400,
                color: AppColors.black,
                maxLines: 10,
              ),
              if (incident.imageUrl != null &&
                  incident.imageUrl!.isNotEmpty) ...[
                SizedBox(height: sizer.h(12)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(sizer.w(8)),
                  child: Image.network(
                    incident.imageUrl!,
                    width: sizer.w(110),
                    height: sizer.h(74),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: sizer.h(150),
                        color: AppColors.grey2,
                        child: Icon(
                          Icons.image_not_supported,
                          color: AppColors.greyText3,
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
                  text: incident.timestamp,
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
