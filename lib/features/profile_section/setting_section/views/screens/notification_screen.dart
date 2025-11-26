import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/notification_controller.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationController());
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
          _NotificationTile(
            title: AppStrings.nearbyIncidents(context),
            subtitle: AppStrings.receiveNotificationsWhenANewMessageArrives(
              context,
            ),
            valueListenable: controller.nearbyIncidentsObs,
            onChanged: controller.toggleNearbyIncidents,
            sizer: sizer,
          ),
          SizedBox(height: sizer.h(16)),
          _NotificationTile(
            title: AppStrings.trustScoreChanges(context),
            subtitle: AppStrings.notificationWhenYourTrustScoreChanges(context),
            valueListenable: controller.trustScoreChangesObs,
            onChanged: controller.toggleTrustScoreChanges,
            sizer: sizer,
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final RxBool valueListenable;
  final void Function(bool) onChanged;
  final AppSizer sizer;

  const _NotificationTile({
    required this.title,
    required this.subtitle,
    required this.valueListenable,
    required this.onChanged,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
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
            value: valueListenable.value,
            onChanged: onChanged,
            activeThumbColor: AppColors.goldenAmber2,
          ),
        ],
      ),
    );
  }
}
