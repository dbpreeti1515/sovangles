import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/notification_controller.dart';

class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final controller = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(
        title: AppStrings.notification(context),
        showBackButton: true,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: sizer.w(20),
          vertical: sizer.h(16),
        ),
        children: [
          /// 🔔 Permission Info Banner
          Obx(() {
            if (controller.isNotificationPermissionGranted.value) {
              return const SizedBox.shrink();
            }

            return Container(
              padding: EdgeInsets.all(sizer.w(12)),
              margin: EdgeInsets.only(bottom: sizer.h(16)),
              decoration: BoxDecoration(
                color: AppColors.goldenAmber2.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text:
                        AppStrings.notificationsAreDisabledEnableNotificationPermissionToReceiveAlerts(
                          context,
                        ),
                    fontSize: sizer.w(12),
                    color: AppColors.shelterBlack,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: sizer.h(8)),
                  GestureDetector(
                    onTap: controller.openNotificationSettings,
                    child: AppText(
                      text: AppStrings.enableNotifications(context),
                      fontSize: sizer.w(12),
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldenAmber2,
                    ),
                  ),
                ],
              ),
            );
          }),

          /// Nearby Incidents
          /// Nearby Incidents
          Obx(
            () => _NotificationTile(
              title: AppStrings.nearbyIncidents(context),
              subtitle: AppStrings.receiveNotificationsWhenANewMessageArrives(
                context,
              ),
              value: controller.nearbyIncidents.value,
              onChanged:
                  controller.isNotificationPermissionGranted.value &&
                      !controller.isUpdatingNearby.value
                  ? controller.toggleNearbyIncidents
                  : null,
              isLoading: controller.isUpdatingNearby.value,
              sizer: sizer,
            ),
          ),

          SizedBox(height: sizer.h(16)),

          Obx(
            () => _NotificationTile(
              title: AppStrings.trustScoreChanges(context),
              subtitle: AppStrings.notificationWhenYourTrustScoreChanges(
                context,
              ),
              value: controller.trustScoreChanges.value,
              onChanged:
                  controller.isNotificationPermissionGranted.value &&
                      !controller.isUpdatingTrustScore.value
                  ? controller.toggleTrustScoreChanges
                  : null,
              sizer: sizer,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final void Function(bool)? onChanged;
  final bool value;
  final bool? isLoading;
  final AppSizer sizer;

  const _NotificationTile({
    required this.title,
    required this.subtitle,
    required this.onChanged,
    required this.sizer,
    required this.value,
    this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: title,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                fontSize: sizer.w(14),
              ),
              SizedBox(height: sizer.h(6)),
              AppText(
                text: subtitle,
                color: AppColors.grey1,
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w400,
              ),
            ],
          ),
        ),

        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.goldenAmber2,
        ),
      ],
    );
  }
}
