// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/home_section/controllers/home_controller.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/features/sos_section/views/widgets/sos_call.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/features/sos_section/views/widgets/custom_containers.dart';

Future<void> showEmergencyAlertDialog(BuildContext context) async {
  final HomeScreenController controller = Get.put(
    HomeScreenController(context: context),
  );
  final String fullAddress = await controller.getAddressFromCoordinates(
    controller.userLocation.value!,
  );
  int countdown = 10;
  late Timer timer;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final RxInt secondsLeft = countdown.obs;
      AppSizer as = AppSizer(context);
      var mq = MediaQuery.of(context).size;
      // Start countdown
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (secondsLeft.value > 0) {
          secondsLeft.value--;
        } else {
          t.cancel();
          // context.pop();

          // sendEmergencyAlert(context);

          sosCall(context);
        }
      });

      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: as.w(16)),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(as.w(20)),
        ),
        child: SizedBox(
          width: mq.width * .95,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: as.h(20),
              vertical: as.h(20),
            ),
            child: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    AppJsonImage.emergency,
                    width: as.w(70),
                    height: as.h(70),
                  ),
                  SizedBox(height: as.h(10)),
                  // Title
                  AppText(
                    text: AppStrings.emergencyAlertTitle(context),
                    fontSize: as.w(20),
                    fontWeight: FontWeight.w700,
                    color: AppColors.redAlert,
                  ),

                  SizedBox(height: as.h(8)),

                  // Description
                  AppText(
                    text: AppStrings.emergencyAlertDescription(context),
                    fontSize: as.w(14),
                    color: AppColors.redAlertText,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w400,
                  ),

                  SizedBox(height: as.h(10)),

                  // Countdown
                  // AppText(
                  //   text: "${secondsLeft.value}",
                  //   fontSize: as.w(40),
                  //   fontWeight: FontWeight.bold,
                  //   color: AppColors.red,
                  // ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          final inAnimation = Tween<Offset>(
                            begin: const Offset(0, 1), // from bottom
                            end: Offset.zero,
                          ).animate(animation);
                          final outAnimation = Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: const Offset(1, 0), // exits to top
                          ).animate(animation);
                          return ClipRect(
                            child: SlideTransition(
                              position: child.key == ValueKey(secondsLeft.value)
                                  ? inAnimation
                                  : outAnimation,
                              child: child,
                            ),
                          );
                        },
                    child: AppText(
                      text: "${secondsLeft.value}",
                      key: ValueKey(secondsLeft.value),
                      fontSize: as.w(40),
                      fontWeight: FontWeight.bold,
                      color: AppColors.red,
                    ),
                  ),

                  AppText(
                    text: AppStrings.emergencyCountdown(context),
                    fontSize: as.w(13),
                    color: AppColors.greyText,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w500,
                    maxLines: 2,
                  ),
                  SizedBox(height: as.h(20)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      text: AppStrings.emergencyWillDo(context),
                      fontSize: as.w(14),
                      fontWeight: FontWeight.w500,
                      color: AppColors.black1,
                    ),
                  ),
                  SizedBox(height: as.h(12)),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.groupIcon,
                    text: AppStrings.notifyNearbyUsers(context),
                  ),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.phoneIcon,
                    text: AppStrings.alertEmergencyContacts(context),
                  ),
                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.locationIcon,
                    text: AppStrings.shareExactLocation(context),
                  ),

                  _buildAlertPoint(
                    as: as,
                    imageUrl: AppSvgs.shieldIcon,
                    text: AppStrings.contactAuthorities(context),
                  ),

                  SizedBox(height: as.h(15)),

                  // Buttons
                  ReusableButton(
                    text: AppStrings.sendAlertNow(context),
                    onTap: () {
                      // timer.cancel();
                      // context.pop();
                      // sendEmergencyAlert(context);

                      sosCall(context);
                    },
                    buttonColor: AppColors.red,
                    textColor: AppColors.white,
                    fontSize: as.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: as.w(10),
                    height: as.h(45),
                    width: double.infinity,
                    iconImage: Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.white,
                      size: as.w(20),
                    ),
                  ),

                  SizedBox(height: as.h(12)),

                  ReusableButton(
                    text: AppStrings.cancel(context),
                    onTap: () {
                      timer.cancel();
                      context.pop();
                    },
                    buttonColor: AppColors.grey2,
                    textColor: AppColors.black1,
                    height: as.h(43),
                    width: double.infinity,
                    fontSize: as.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: as.w(10),
                    borderColor: AppColors.borderColor2,
                  ),

                  SizedBox(height: as.h(20)),

                  // Current location
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(as.w(12)),
                    decoration: BoxDecoration(
                      color: AppColors.greyContainer,
                      borderRadius: BorderRadius.circular(as.w(10)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          text: AppStrings.currentLocation(context),
                          fontWeight: FontWeight.w600,
                          fontSize: as.w(14),
                          color: AppColors.black1,
                        ),
                        SizedBox(height: as.h(6)),
                        AppText(
                          text: fullAddress,
                          color: AppColors.shelterGrey,
                          fontSize: as.w(12),
                          fontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: as.h(20)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  ).then((_) {
    // Ensure timer stops if dialog closed early
    if (timer.isActive) timer.cancel();
  });
}

// Helper widget for the list items
Widget _buildAlertPoint({
  required AppSizer as,
  String? imageUrl,
  required String text,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: as.h(6)),
    child: Row(
      children: [
        imageUrl != null
            ? SvgPicture.asset(
                imageUrl,
                width: as.w(18),
                height: as.h(18),
                fit: BoxFit.scaleDown,
              )
            : SizedBox.shrink(),
        SizedBox(width: as.w(8)),
        Expanded(
          child: AppText(
            text: text,
            fontSize: as.w(13),
            color: AppColors.black1,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

void sendEmergencyAlert(BuildContext context) {
  final SosController controller = Get.put(SosController(context: context));

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      AppSizer as = AppSizer(context);
      var mq = MediaQuery.of(context).size;
      // Start countdown

      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: as.w(16)),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(as.w(20)),
        ),
        child: SizedBox(
          width: mq.width * .95,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: as.h(20),
              vertical: as.h(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  AppJsonImage.insurance,
                  width: as.w(70),
                  height: as.h(70),
                ),
                SizedBox(height: as.h(10)),
                // Title
                AppText(
                  text: AppStrings.alertSentSuccessfully(context),
                  fontSize: as.w(20),
                  fontWeight: FontWeight.w600,
                  color: AppColors.greenText,
                ),

                SizedBox(height: as.h(8)),

                // Description
                AppText(
                  text: AppStrings.alertSentSuccessfullyDescription(context),
                  fontSize: as.w(14),
                  color: AppColors.greenText2,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w400,
                ),

                SizedBox(height: as.h(10)),

                CommonContainer(
                  imageUrl: AppSvgs.groupIcon,
                  title: AppStrings.nearbyUsersNotified(context),
                  value: "${controller.nearbyUsersCount} users",
                  containerColor: AppColors.greenContainer,
                  userContainerColor: AppColors.greenText3,
                  imageColor: AppColors.green,
                  userContainerTextColor: AppColors.greenText,
                ),
                SizedBox(height: as.h(10)),

                CommonContainer(
                  imageUrl: AppSvgs.emergencyCallingIcon,
                  title: AppStrings.emergencyContacts(context),
                  value: "${controller.emergencyContactsCount} Contacted",
                  containerColor: AppColors.blueContainer,
                  userContainerColor: AppColors.blueText2,
                  userContainerTextColor: AppColors.blueText,
                ),
                SizedBox(height: as.h(20)),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: as.w(8)),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: as.w(14),
                      vertical: as.h(14),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orangeContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.orangeBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: AppColors.orangeBorder,
                              size: as.w(10),
                            ),
                            SizedBox(width: as.w(6)),
                            AppText(
                              text: AppStrings.alertActive(context),
                              fontWeight: FontWeight.w500,
                              fontSize: as.w(14),
                              color: AppColors.brownText,
                            ),
                          ],
                        ),
                        SizedBox(width: as.w(10)),
                        AppText(
                          text: AppStrings.alertActiveDescription(context),
                          fontSize: as.w(14),
                          color: AppColors.brownText2,
                          fontWeight: FontWeight.w400,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: as.h(10)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    text: AppStrings.whileYouWait(context),
                    fontSize: as.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.black1,
                  ),
                ),
                SizedBox(height: as.h(5)),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.stayInAWellLitPublicAreaIfPossible(context),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.keepYourPhoneVisibleAndCharged(context),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.lookForApproachingHelp(context),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.call911IfInImmediateDanger(context),
                ),

                // Align(
                //   alignment: Alignment.centerLeft,
                //   child: AppText(
                //     text:
                //         "• Stay in a well-lit, public area if possible\n"
                //         "• Keep your phone visible and charged\n"
                //         "• Look for approaching help\n"
                //         "• Call 911 if in immediate danger",
                //     fontSize: as.w(14),
                //     fontWeight: FontWeight.w400,
                //     color: AppColors.black1,
                //     maxLines: 4,
                //   ),
                // ),
                SizedBox(height: as.h(15)),

                ReusableButton(
                  text: AppStrings.iAmSafe(context),
                  onTap: () {
                    AppBottomSheet.showCustomBottomSheet(
                      context,
                      submitTap: () {
                        controller.cancelEmergencyAlert(context);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        controller.isSnackBarActive.value = false;
                        context.pop();
                        context.pop();
                      },
                      yesText: AppStrings.yes(context),
                      noText: AppStrings.no(context),
                      message: AppStrings.iAmSafeDescription(context),
                    );
                  },
                  buttonColor: AppColors.grey2,
                  textColor: AppColors.black1,
                  height: as.h(45),
                  width: double.infinity,
                  fontSize: as.w(14),
                  fontWeight: FontWeight.w600,
                  borderRadius: as.w(10),
                  borderColor: AppColors.borderColor2,
                ),

                SizedBox(height: as.h(10)),
                GestureDetector(
                  onTap: controller.isSnackBarActive.value
                      ? () {
                          // the alert is alredy activated
                          Navigator.pop(context);
                          Fluttertoast.showToast(
                            msg: AppStrings.alertIsAlreadyActivated(context),
                          );
                        }
                      : () async {
                          final snackbarContext = GoRouter.of(
                            context,
                          ).routerDelegate.navigatorKey.currentContext;
                          final alertTitle = AppStrings.alertSentSuccessfully(
                            context,
                          );

                          context.pop();

                          if (snackbarContext != null) {
                            Future.delayed(
                              const Duration(milliseconds: 200),
                              () {
                                emergencySnackBar(
                                  context: snackbarContext,
                                  title: alertTitle,
                                );
                              },
                            );
                          }
                          await controller.shareCurrentLocationToWhatsApp();
                        },

                  child: AppText(
                    text: AppStrings.keepAlertActiveAndClose(context),
                    fontSize: as.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.red,
                    textDecoration: TextDecoration.underline,
                  ),
                ),
                SizedBox(height: as.h(10)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.access_time,
                      size: as.w(16),
                      color: AppColors.greyText,
                    ),
                    SizedBox(width: as.w(6)),
                    AppText(
                      text:
                          "${AppStrings.alertSent(context)} ${controller.emergencyTime} ${AppStrings.secondsAgo(context)}",
                      fontSize: as.w(13),
                      fontWeight: FontWeight.w400,
                      color: AppColors.greyText,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
