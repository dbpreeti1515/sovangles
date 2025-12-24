import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';
import 'package:sovangels/features/home_section/models/nearby_alerts_model.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class AlertBottomSheet {
  static void showAlertBottomSheet(BuildContext context) {
    final sizer = AppSizer(context);
    final AlertController alertController = Get.put(AlertController());
    // Refresh alerts each time the sheet opens to avoid stale data
    alertController.fetchNearbyAlerts();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(20))),
      ),
      builder: (context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: sizer.h(700)),
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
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

              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.all(sizer.w(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          text: AppStrings.nearbyEmergencyAlert(context),
                          fontSize: sizer.w(16),
                          fontWeight: FontWeight.w600,
                          color: AppColors.black1,
                        ),
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Icon(
                            CupertinoIcons.xmark_circle,
                            size: sizer.w(24),
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // alerts area
                  Flexible(
                    // Reactively render API data or loader/empty states
                    child: Obx(() {
                      if (alertController.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final alerts = alertController.nearbyAlerts;
                      if (alerts.isEmpty) {
                        return Center(
                          child: AppText(
                            text: 'No nearby alerts found',
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: sizer.w(20)),
                        itemCount: alerts.length,
                        itemBuilder: (context, index) {
                          final alert = alerts[index];
                          return _buildAlertCard(
                            context,
                            sizer,
                            alert,
                            alertController,
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildAlertCard(
    BuildContext context,
    AppSizer sizer,
    NearbyAlertItem alert,
    AlertController controller,
  ) {
    // Backend currently omits avatar/trust/distance; use fallbacks
    final profileImageUrl = '';
    final trustPercentage = alert.nearbyUsersCount.toDouble();
    final statusText = alert.status;
    final locationText = alert.user.location.fullAddress;
    final distanceText = _formatDistance(alert);
    // API does not currently provide trust score/distance; use available fields.

    // final bool isActive = alert.status == AppStrings.active(context);
    final Color borderColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    final Color statusColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    final Color distanceColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    final bottomBarController = Get.put(BottomBarController());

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
          Row(
            children: [
              // Profile picture
              Container(
                width: sizer.w(40),
                height: sizer.h(40),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.grey2,
                  image: profileImageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(profileImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: profileImageUrl.isEmpty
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
                      text: alert.user.fullName,
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                    SizedBox(height: sizer.h(3)),
                    AppText(
                      text:
                          '${AppStrings.trustScore(context)}: ${trustPercentage.toStringAsFixed(0)}%',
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
                  text: statusText,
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
                colorFilter: ColorFilter.mode(
                  AppColors.black1,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: sizer.w(8)),
              SizedBox(
                width: sizer.w(200),
                child: AppText(
                  text: locationText,
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w400,
                  color: AppColors.black1,
                  maxLines: 2,
                ),
              ),
              Spacer(),
              AppText(
                text: distanceText,
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w500,
                color: distanceColor,
              ),
            ],
          ),
          SizedBox(height: sizer.h(12)),

          Obx(() {
            log("********************${controller.isButtonTapped(alert.id)}");
            return controller.isButtonTapped(alert.id)
                ? Row(
                    children: [
                      Expanded(
                        child: ReusableButton(
                          onTap: () {
                            controller.toggleButtonState(alert.id);
                          },
                          text: AppStrings.navigate(context),
                          height: sizer.h(30),
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w500,
                          textColor: AppColors.black,
                          buttonColor: AppColors.white,
                          borderRadius: sizer.w(5),
                          borderColor: AppColors.black,
                          iconImage: Transform.rotate(
                            angle: 0,
                            child: Icon(
                              CupertinoIcons.location,
                              size: sizer.w(16),
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: sizer.w(12)),
                      Expanded(
                        child: ReusableButton(
                          onTap: () {
                            bottomBarController.changeTab(1);
                            context.pop();
                          },
                          text: AppStrings.startChat(context),
                          height: sizer.h(30),
                          fontSize: sizer.w(12),
                          fontWeight: FontWeight.w500,
                          textColor: AppColors.black,
                          buttonColor: AppColors.white,
                          borderRadius: sizer.w(5),
                          borderColor: AppColors.black,
                          iconImage: SvgPicture.asset(
                            AppSvgs.unSelectChatIcon,
                            width: sizer.w(16),
                            // fit: BoxFit.scaleDown,
                          ),
                        ),
                      ),
                    ],
                  )
                : ReusableButton(
                    onTap: () {
                      controller.toggleButtonState(alert.id);
                    },
                    text: controller.getButtonText(alert.id, context),
                    height: sizer.h(30),
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w500,
                    textColor: AppColors.white,
                    buttonColor: controller.getButtonColor(alert.id),
                    borderRadius: sizer.w(5),
                    borderColor: AppColors.red,
                    width: double.infinity,
                    iconImage: Icon(
                      CupertinoIcons.exclamationmark_triangle,
                      size: sizer.w(16),
                      color: AppColors.white,
                    ),
                  );
          }),
        ],
      ),
    );
  }

  static String _formatDistance(NearbyAlertItem alert) {
    final coords = alert.user.location.coordinates;
    if (coords.length >= 2) {
      final lat = coords[1];
      final lng = coords[0];
      return "${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}";
    }
    return '--';
  }
}
