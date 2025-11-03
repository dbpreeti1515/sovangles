import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

// Alert data model
class EmergencyAlert {
  final String name;
  final String profileImageUrl;
  final double trustPercentage;
  final String status; // 'Active' or 'Resolved'
  final String location;
  final String distance;
  final int respondingCount;

  EmergencyAlert({
    required this.name,
    required this.profileImageUrl,
    required this.trustPercentage,
    required this.status,
    required this.location,
    required this.distance,
    required this.respondingCount,
  });
}

Widget alertBottomsheet(BuildContext context) {
  final sizer = AppSizer(context);
  // Initialize GetX controller
  final AlertController alertController = Get.put(AlertController());

  // Sample data - replace with your actual data source
  final List<EmergencyAlert> alerts = [
    EmergencyAlert(
      name: 'Brooklyn Simmons',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 87.0,
      status: 'Active',
      location: '8502 Preston Rd. Inglewood, Maine 98380',
      distance: '0.3 km away',
      respondingCount: 3,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: 'Active',
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '1 km away',
      respondingCount: 0,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: 'Resolved',
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '0.3 km away',
      respondingCount: 10,
    ),
  ];

  return DraggableScrollableSheet(
    initialChildSize: 0.75,
    minChildSize: 0.75,
    maxChildSize: 0.75,
    builder: (context, scrollController) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(sizer.w(20)),
            topRight: Radius.circular(sizer.w(20)),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 0,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(sizer.w(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text: 'Nearby Emergency Alert',
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w600,
                    color: AppColors.black1,
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      CupertinoIcons.xmark_circle,
                      size: sizer.w(24),
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            // Alert list
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: EdgeInsets.symmetric(horizontal: sizer.w(20)),
                itemCount: alerts.length,
                itemBuilder: (context, index) {
                  return _buildAlertCard(
                    context,
                    sizer,
                    alerts[index],
                    index,
                    alertController,
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildAlertCard(
  BuildContext context,
  AppSizer sizer,
  EmergencyAlert alert,
  int alertIndex,
  AlertController controller,
) {
  final bool isActive = alert.status == 'Active';
  final Color borderColor = isActive ? AppColors.red : AppColors.lightGreen;
  final Color statusColor = isActive ? AppColors.red : AppColors.lightGreen;
  final Color distanceColor = isActive ? AppColors.red : AppColors.lightGreen;

  return Container(
    margin: EdgeInsets.only(bottom: sizer.h(16)),
    padding: EdgeInsets.all(sizer.w(8)),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(sizer.w(12)),
      border: Border.all(color: borderColor, width: sizer.w(4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile, Name, Trust, Status row
        Row(
          children: [
            // Profile picture
            Container(
              width: sizer.w(40),
              height: sizer.h(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.grey2,
                image: alert.profileImageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(alert.profileImageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: alert.profileImageUrl.isEmpty
                  ? Icon(
                      Icons.person,
                      size: sizer.w(28),
                      color: AppColors.grey1,
                    )
                  : null,
            ),
            SizedBox(width: sizer.w(12)),

            // Name and Trust
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: alert.name,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                  SizedBox(height: sizer.h(3)),
                  AppText(
                    text: 'Trust: ${alert.trustPercentage.toStringAsFixed(0)}%',
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w500,
                    color: AppColors.greenText,
                  ),
                ],
              ),
            ),

            // Status badge
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(12.26),
                vertical: sizer.h(1.76),
              ),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(sizer.w(6)),
              ),
              child: AppText(
                text: alert.status,
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
          ],
        ),

        SizedBox(height: sizer.h(12)),

        // Location
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(
              AppSvgs.locationOnIcon,
              width: sizer.w(20),
              colorFilter: ColorFilter.mode(AppColors.black1, BlendMode.srcIn),
            ),
            SizedBox(width: sizer.w(8)),
            Expanded(
              child: AppText(
                text: alert.location,
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w400,
                color: AppColors.black1,
                maxLines: 2,
              ),
            ),
            SizedBox(width: sizer.w(8)),
            AppText(
              text: alert.distance,
              fontSize: sizer.w(12),
              fontWeight: FontWeight.w500,
              color: distanceColor,
            ),
          ],
        ),

        SizedBox(height: sizer.h(12)),

        // Responding count
        Row(
          children: [
            Icon(
              Icons.thumb_up_outlined,
              size: sizer.w(20),
              color: AppColors.black1,
            ),
            SizedBox(width: sizer.w(6)),
            AppText(
              text: '${alert.respondingCount} people Responding',
              fontSize: sizer.w(12),
              fontWeight: FontWeight.w400,
              color: AppColors.black1,
            ),
          ],
        ),

        // I Can Help button (only for active alerts)
        if (isActive) ...[
          SizedBox(height: sizer.h(12)),
          Obx(
            () => SizedBox(
              width: double.infinity,
              child: ReusableButton(
                onTap: () {
                  // TODO: Navigate to the alert location
                  controller.toggleButtonState(alertIndex);
                },
                text: controller.getButtonText(alertIndex),
                height: sizer.h(30),
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w500,
                textColor: controller.isButtonTapped(alertIndex)
                    ? Colors.black
                    : AppColors.white,
                buttonColor: controller.getButtonColor(alertIndex),
                borderRadius: sizer.w(5),
                borderColor: controller.isButtonTapped(alertIndex)
                    ? Colors.black
                    : AppColors.red,
                width: double.infinity,
                iconImage: controller.isButtonTapped(alertIndex)
                    ? Transform.rotate(
                        angle: 0, // Rotate by 15 degrees
                        child: Icon(
                          CupertinoIcons.location,
                          size: sizer.w(16),
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : Icon(
                        CupertinoIcons.exclamationmark_triangle,
                        size: sizer.w(16),
                        color: AppColors.white,
                      ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
