import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

// Incident data model
class IncidentReport {
  final String userName;
  final String profileImageUrl;
  final String incidentType;
  final String comment;
  final String? imageUrl;
  final String timestamp;
  final int upvotes;
  final int downvotes;

  IncidentReport({
    required this.userName,
    required this.profileImageUrl,
    required this.incidentType,
    required this.comment,
    this.imageUrl,
    required this.timestamp,
    this.upvotes = 0,
    this.downvotes = 0,
  });
}

Widget incidentSheet(BuildContext context) {
  final sizer = AppSizer(context);
  final controller = Get.put(IncidentSheetController());

  return DraggableScrollableSheet(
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
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: sizer.h(12)),
                  // Category tags row
                  Obx(
                    () => Wrap(
                      spacing: sizer.w(8),
                      runSpacing: sizer.h(8),
                      children: controller.incidentTags.map((tag) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: sizer.w(12),
                            vertical: sizer.h(6),
                          ),
                          decoration: BoxDecoration(
                            color: tag["bgColor"],
                            borderRadius: BorderRadius.circular(sizer.w(14)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (tag["icon"] != null) ...[
                                Icon(
                                  tag["icon"],
                                  size: sizer.w(14),
                                  color: tag["color"],
                                ),
                                SizedBox(width: sizer.w(4)),
                              ],
                              AppText(
                                text: tag["label"],
                                fontSize: sizer.w(12),
                                fontWeight: FontWeight.w500,
                                color: tag["color"],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: sizer.h(16)),
                  // Location title
                  Obx(
                    () => AppText(
                      text: controller.locationName.value,
                      fontSize: sizer.w(24),
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  SizedBox(height: sizer.h(4)),
                  // Location address
                  Obx(
                    () => AppText(
                      text: controller.locationAddress.value,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w400,
                      color: AppColors.greyText3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: sizer.h(16)),
            // Incident reports list
            Expanded(
              child: Obx(
                () => ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
                  itemCount: controller.incidents.length,
                  itemBuilder: (context, index) {
                    final incident = controller.incidents[index];
                    final tagStyle = controller.getTagStyle(
                      incident.incidentType,
                    );
                    return Container(
                      margin: EdgeInsets.only(bottom: sizer.h(20)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // User info row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                          image: NetworkImage(
                                            incident.profileImageUrl,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: incident.profileImageUrl.isEmpty
                                    ? Icon(
                                        Icons.person,
                                        size: sizer.w(24),
                                        color: AppColors.greyText4,
                                      )
                                    : null,
                              ),
                              SizedBox(width: sizer.w(12)),
                              // Name and tag
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        AppText(
                                          text: incident.userName,
                                          fontSize: sizer.w(14),
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.black,
                                        ),
                                        SizedBox(width: sizer.w(8)),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: sizer.w(8),
                                            vertical: sizer.h(4),
                                          ),
                                          decoration: BoxDecoration(
                                            color: tagStyle["bgColor"],
                                            borderRadius: BorderRadius.circular(
                                              sizer.w(10),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (tagStyle["icon"] != null) ...[
                                                Icon(
                                                  tagStyle["icon"],
                                                  size: sizer.w(12),
                                                  color: tagStyle["color"],
                                                ),
                                                SizedBox(width: sizer.w(4)),
                                              ],
                                              AppText(
                                                text: incident.incidentType,
                                                fontSize: sizer.w(10),
                                                fontWeight: FontWeight.w500,
                                                color: tagStyle["color"],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Like/Dislike buttons
                              Row(
                                children: [
                                  Obx(() {
                                    final isLiked = controller.isLiked(index);
                                    return Container(
                                      width: sizer.w(32),
                                      height: sizer.w(32),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: isLiked
                                              ? AppColors.primary
                                              : AppColors.greyBorder,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          sizer.w(6),
                                        ),
                                        color: isLiked
                                            ? AppColors.primary.withOpacity(0.1)
                                            : Colors.transparent,
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: Icon(
                                          isLiked
                                              ? Icons.thumb_up
                                              : Icons.thumb_up_outlined,
                                          size: sizer.w(16),
                                          color: isLiked
                                              ? AppColors.primary
                                              : AppColors.greyText4,
                                        ),
                                        onPressed: () =>
                                            controller.toggleLike(index),
                                      ),
                                    );
                                  }),
                                  SizedBox(width: sizer.w(8)),
                                  Obx(() {
                                    final isDisliked = controller.isDisliked(
                                      index,
                                    );
                                    return Container(
                                      width: sizer.w(32),
                                      height: sizer.w(32),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: isDisliked
                                              ? AppColors.redAlertText
                                              : AppColors.greyBorder,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          sizer.w(6),
                                        ),
                                        color: isDisliked
                                            ? AppColors.redAlertText
                                                  .withOpacity(0.1)
                                            : Colors.transparent,
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: Icon(
                                          isDisliked
                                              ? Icons.thumb_down
                                              : Icons.thumb_down_outlined,
                                          size: sizer.w(16),
                                          color: isDisliked
                                              ? AppColors.redAlertText
                                              : AppColors.greyText4,
                                        ),
                                        onPressed: () =>
                                            controller.toggleDislike(index),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: sizer.h(12)),
                          // Comment text
                          AppText(
                            text: incident.comment,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w400,
                            color: AppColors.black,
                          ),
                          // Image if available
                          if (incident.imageUrl != null &&
                              incident.imageUrl!.isNotEmpty) ...[
                            SizedBox(height: sizer.h(12)),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(sizer.w(8)),
                              child: Container(
                                width: double.infinity,
                                height: sizer.h(150),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    sizer.w(8),
                                  ),
                                  color: AppColors.grey2,
                                  image: DecorationImage(
                                    image: NetworkImage(incident.imageUrl!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: sizer.h(12)),
                          // Timestamp
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppText(
                              text: incident.timestamp,
                              fontSize: sizer.w(12),
                              fontWeight: FontWeight.w400,
                              color: AppColors.greyText4,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            // Bottom section with button and warning
            Padding(
              padding: EdgeInsets.all(sizer.w(16)),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: sizer.h(50),
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldenAmber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(sizer.w(12)),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText(
                            text: "Create Incidence Comment",
                            fontSize: sizer.w(16),
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                          SizedBox(width: sizer.w(8)),
                          Icon(
                            Icons.edit_outlined,
                            size: sizer.w(18),
                            color: AppColors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: sizer.h(8)),
                  AppText(
                    text: "ID not verified. Please verify first.",
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w400,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
