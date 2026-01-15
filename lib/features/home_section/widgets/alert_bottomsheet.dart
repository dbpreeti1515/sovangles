import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/home_section/models/nearby_alerts_model.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

import '../../../data/services/chat_service.dart';
import '../../../utils/constants/enums.dart';
import '../../chatting_section/Model/chat_list_model.dart';

class AlertBottomSheet {
  static void showAlertBottomSheet(BuildContext context) {
    final sizer = AppSizer(context);
    final AlertController alertController = Get.put(AlertController());

    // Get user location for distance calculation
    alertController.getCurrentUserLocation();
    alertController.fetchNearbyAlerts();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                color: AppColors.white,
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
                    child: Obx(() {
                      if (alertController.isLoading.value) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.goldenAmber,
                          ),
                        );
                      }

                      if (alertController.errorMessage.value.isNotEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(sizer.w(20)),
                            child: AppText(
                              text:
                                  'Error: ${alertController.errorMessage.value}',
                              fontSize: sizer.w(14),
                              color: AppColors.red,
                            ),
                          ),
                        );
                      }

                      if (alertController.alerts(context).isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(sizer.w(20)),
                            child: AppText(
                              text: 'No nearby alerts found',
                              fontSize: sizer.w(14),
                              color: AppColors.black1,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: sizer.w(20)),
                        itemCount: alertController.alerts(context).length,
                        itemBuilder: (context, index) {
                          return _buildAlertCard(
                            context,
                            sizer,
                            alertController.alerts(context)[index],
                            index,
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
    NearbyAlertUser alert,
    int alertIndex,
    AlertController controller,
  ) {
    // final bool isActive = alert.status == AppStrings.active(context);
    final Color borderColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    final Color statusColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    final Color distanceColor =
        AppColors.red; // {isActive ? AppColors.red : AppColors.lightGreen;}
    // final bottomBarController = Get.put(BottomBarController());
    final distance = controller.calculateDistance(alert);
    // final chatService = ChatService.instance;
    Widget buildChatActionButton({
      required NearbyAlertUser alert,
      required BuildContext context,
    }) {
      final chatService = ChatService.instance;

      switch (alert.chatRequestStatus) {
        case ChatRequestStatus.notRequested:
          return ReusableButton(
            onTap: () {
              controller.updateChatRequestStatus(
                index: alertIndex,
                status: ChatRequestStatus.pending,
              );

              chatService.sendChatRequest(alert.id, alert.sosId);
              // chatService.sendChatRequest(alert.id, alert.sosId);
            },
            text: AppStrings.startChat(context),
            buttonColor: AppColors.white,
            textColor: AppColors.black,
            borderColor: AppColors.black,
            height: sizer.h(30),
            fontSize: sizer.w(12),
            fontWeight: FontWeight.w500,
            borderRadius: 5,
            iconImage: SvgPicture.asset(AppSvgs.unSelectChatIcon, width: 16),
          );

        case ChatRequestStatus.pending:
          return ReusableButton(
            onTap: null,
            text: AppStrings.requestSent(context),
            buttonColor: AppColors.grey2,
            textColor: AppColors.grey1,
            borderColor: AppColors.grey2,
            height: sizer.h(30),
            fontSize: sizer.w(12),
            fontWeight: FontWeight.w500,
            borderRadius: 5,
            iconImage: Icon(
              CupertinoIcons.clock,
              color: AppColors.grey1,
              size: 16,
            ),
          );

        case ChatRequestStatus.active:
          return ReusableButton(
            onTap: () {
              context.push(
                AppConstants.chatScreenRoute,
                extra: {
                  'chatId': alert.chatRoomId,
                  'appointedUser': Participants(
                    userId: alert.id,
                    fullName: alert.fullName,
                    profilePicture: ProfilePicture(url: alert.profileImage),
                  ),
                },
              );
            },
            text: AppStrings.openChat(context),
            buttonColor: AppColors.green,
            textColor: AppColors.white,
            borderColor: AppColors.green,
            borderRadius: 5,
            iconImage: SvgPicture.asset(
              AppSvgs.unSelectChatIcon,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
              width: 16,
            ),
          );

        case ChatRequestStatus.rejected:
          return ReusableButton(
            onTap: null,
            text: AppStrings.rejected(context),
            buttonColor: AppColors.red.withAlpha((0.1 * 255).round()),
            textColor: AppColors.red,
            borderColor: AppColors.red,
            iconImage: Icon(
              CupertinoIcons.xmark_circle,
              color: AppColors.red,
              size: 16,
            ),
          );
      }
    }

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
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(sizer.w(20)),
                  child: alert.profileImage.isNotEmpty
                      ? CacheImage(
                          image: alert.profileImage,
                          width: sizer.w(40),
                          height: sizer.h(40),
                          fit: BoxFit.cover,
                          errorWidget: Icon(
                            Icons.person,
                            size: sizer.w(28),
                            color: AppColors.grey1,
                          ),
                        )
                      : Icon(
                          Icons.person,
                          size: sizer.w(28),
                          color: AppColors.grey1,
                        ),
                ),
              ),
              SizedBox(width: sizer.w(12)),

              // Name and Trust
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: alert.fullName.toString().capitalize ?? '',
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                    SizedBox(height: sizer.h(3)),
                    AppText(
                      text:
                          '${AppStrings.trustScore(context)}: ${alert.trustScorePercent.toStringAsFixed(2)} %',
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
                colorFilter: ColorFilter.mode(
                  AppColors.black1,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: sizer.w(8)),
              SizedBox(
                width: sizer.w(200),
                child: AppText(
                  text: alert.location?.fullAddress ?? '',
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w400,
                  color: AppColors.black1,
                  maxLines: 2,
                ),
              ),
              Spacer(),
              if (distance.isNotEmpty)
                AppText(
                  text: distance,
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w500,
                  color: distanceColor,
                ),
            ],
          ),
          SizedBox(height: sizer.h(12)),

          Obx(() {
            log("********************${controller.isButtonTapped(alertIndex)}");
            return controller.isButtonTapped(alertIndex)
                ? Row(
                    children: [
                      Expanded(
                        child: ReusableButton(
                          onTap: () {
                            final lat = alert.location?.coordinates[1] ?? 0.0;
                            final lng = alert.location?.coordinates[0] ?? 0.0;

                            final userId = alert.id;
                            final sosId = alert.sosId;

                            Get.put(
                                  MapController(),
                                ).destinationController.text =
                                alert.location?.fullAddress ?? '';

                            Get.put(
                              MapController(),
                            ).setDestinationLocation(LatLng(lat, lng));

                            // ✅ push route with params
                            final url = Uri(
                              path: AppConstants.mapRoute,
                              queryParameters: {
                                "q": "$lat,$lng",
                                "userId": userId,
                                "sosId": sosId,
                              },
                            ).toString();

                            context.push(url);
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
                              color: AppColors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: sizer.w(12)),
                      Expanded(
                        child: buildChatActionButton(
                          alert: alert,
                          context: context,
                        ),
                      ),

                      // Expanded(
                      //   child: ReusableButton(
                      //     onTap: () async{
                      //       bottomBarController.changeTab(1);
                      //       final prefs = UserPreferences();
                      //     //  final userId = await prefs.getUserId();
                      //       final sosId = alert.sosId;
                      //
                      //       chatService.sendChatRequest(alert.id ?? "", sosId);
                      //       context.pop();
                      //     },
                      //     text:alert.chatRequestStatus == "pending" ? AppStrings.startChat(context) : AppStrings.acceptedChat(context),
                      //  //   AppStrings.startChat(context),
                      //     height: sizer.h(30),
                      //     fontSize: sizer.w(12),
                      //     fontWeight: FontWeight.w500,
                      //     textColor: AppColors.black,
                      //     buttonColor: AppColors.white,
                      //     borderRadius: sizer.w(5),
                      //     borderColor: AppColors.black,
                      //     iconImage: SvgPicture.asset(
                      //       AppSvgs.unSelectChatIcon,
                      //       width: sizer.w(16),
                      //       // fit: BoxFit.scaleDown,
                      //     ),
                      //   ),
                      // ),
                    ],
                  )
                : ReusableButton(
                    onTap: () async {
                      // final prefs = UserPreferences();
                      // final userId = await prefs.getUserId();
                      // final sosId = alert.sosId;
                      // ChatService().sendChatRequest(userId ?? "", sosId);
                      controller.toggleButtonState(alertIndex);
                    },
                    text: controller.getButtonText(alertIndex, context),
                    height: sizer.h(30),
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w500,
                    textColor: AppColors.white,
                    buttonColor: controller.getButtonColor(alertIndex),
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
}
