import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/home_section/controllers/home_controller.dart';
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
import 'package:sovangels/utils/helper/context_helper.dart';
import 'package:sovangels/utils/helper/date_formater.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

Future<void> showEmergencyAlertDialog(BuildContext context) async {
  // 🔴 EXIT EARLY
  if (_isOnChatDetailScreen(context)) {
    return;
  }
  final HomeScreenController controller = Get.put(HomeScreenController());
  final SosController sosController = Get.put(SosController());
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
          // Pass the dialog's context to the controller method
          final safeContext = ContextHelper.getSafeContext(context);
          if (safeContext != null) {
            sosController.sendEmergencyAlert(safeContext);
          }
        }
      });

      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 100,
        ),
        child: Dialog(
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
                                position:
                                    child.key == ValueKey(secondsLeft.value)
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
                        timer.cancel();
                        // Use safe context
                        final safeContext = ContextHelper.getSafeContext(
                          context,
                        );
                        if (safeContext != null) {
                          sosController.sendEmergencyAlert(safeContext);
                        }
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

void sendEmergencyAlert([BuildContext? context]) {
  // 🔴 EXIT EARLY
  // if (_isOnChatDetailScreen(context)) {
  //   return;
  // }
  // Get safe context from multiple sources
  final effectiveContext = ContextHelper.getSafeContext(context);

  // If no valid context, return early
  if (effectiveContext == null) {
    return;
  }

  // Check if we're on the chat detail screen - if so, don't show the dialog
  if (_isOnChatDetailScreen(effectiveContext)) {
    // Don't show dialog on chat screen, just return
    return;
  }

  // Get or create controller
  SosController controller;
  try {
    controller = Get.find<SosController>();
    // Update context if controller exists
    controller.context = effectiveContext;
  } catch (e) {
    controller = Get.put(SosController(context: effectiveContext));
  }

  // Ensure we have a context with MaterialLocalizations for the dialog
  // The builder context will automatically have MaterialLocalizations
  // since it's within the MaterialApp tree when useRootNavigator is true

  showDialog(
    context: effectiveContext,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (builderContext) {
      AppSizer as = AppSizer(builderContext);
      var mq = MediaQuery.of(builderContext).size;
      // Start countdown

      // Check if we're on the chat detail screen to add bottom padding
      // Do this inside builder to ensure context is ready
      bool isOnChatScreen = false;
      try {
        isOnChatScreen = _isOnChatDetailScreen(builderContext);
      } catch (e) {
        // If detection fails, default to false (no padding)
        isOnChatScreen = false;
      }

      // Add bottom padding if on chat detail screen to avoid covering chat input
      // Chat input field is approximately 80-100px tall, so we add extra padding
      final double bottomPadding = isOnChatScreen ? as.h(0) : 0;

      return Dialog(
        insetPadding: EdgeInsets.only(
          left: as.w(16),
          right: as.w(16),
          top: as.w(16),
          bottom: bottomPadding,
        ),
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
                  text: AppStrings.alertSentSuccessfully(builderContext),
                  fontSize: as.w(20),
                  fontWeight: FontWeight.w600,
                  color: AppColors.greenText,
                ),

                SizedBox(height: as.h(8)),

                // Description
                AppText(
                  text: AppStrings.alertSentSuccessfullyDescription(
                    builderContext,
                  ),
                  fontSize: as.w(14),
                  color: AppColors.greenText2,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w400,
                ),

                SizedBox(height: as.h(10)),

                CommonContainer(
                  imageUrl: AppSvgs.groupIcon,
                  title: AppStrings.nearbyUsersNotified(builderContext),
                  value:
                      "${controller.sendSosData.value?.countOfNearbyUsers ?? controller.sosModel.value?.nearbyUsersCount} users",
                  containerColor: AppColors.greenContainer,
                  userContainerColor: AppColors.greenText3,
                  imageColor: AppColors.green,
                  userContainerTextColor: AppColors.greenText,
                ),
                SizedBox(height: as.h(10)),

                CommonContainer(
                  imageUrl: AppSvgs.emergencyCallingIcon,
                  title: AppStrings.emergencyContacts(builderContext),
                  value:
                      "${controller.sosModel.value?.emergencyContactsCount ?? 0} Contacted",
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
                              text: AppStrings.alertActive(builderContext),
                              fontWeight: FontWeight.w500,
                              fontSize: as.w(14),
                              color: AppColors.brownText,
                            ),
                          ],
                        ),
                        SizedBox(width: as.w(10)),
                        AppText(
                          text: AppStrings.alertActiveDescription(
                            builderContext,
                          ),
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
                    text: AppStrings.whileYouWait(builderContext),
                    fontSize: as.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.black1,
                  ),
                ),
                SizedBox(height: as.h(5)),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.stayInAWellLitPublicAreaIfPossible(
                    builderContext,
                  ),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.keepYourPhoneVisibleAndCharged(
                    builderContext,
                  ),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.lookForApproachingHelp(builderContext),
                ),
                _buildAlertPoint(
                  as: as,
                  text: AppStrings.call911IfInImmediateDanger(builderContext),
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
                  text: AppStrings.iAmSafe(builderContext),
                  onTap: () {
                    final safeContext = ContextHelper.getSafeContext(
                      builderContext,
                    );
                    if (safeContext != null) {
                      AppBottomSheet.showCustomBottomSheet(
                        safeContext,
                        submitTap: () {
                          // Pass builderContext to ensure the dialog can be closed
                          controller.cancelEmergencyAlert(builderContext);
                        },
                        yesText: AppStrings.yes(safeContext),
                        noText: AppStrings.no(safeContext),
                        message: AppStrings.iAmSafeDescription(safeContext),
                      );
                    }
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
                  onTap: () => builderContext.pop(),

                  child: AppText(
                    text: AppStrings.keepAlertActiveAndClose(builderContext),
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
                          "${AppStrings.alertSent(builderContext)} ${DateFormater.timeAgo(controller.sosModel.value?.createdAt ?? DateTime.now().toString())} ${AppStrings.secondsAgo(builderContext)}",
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

/// Helper function to check if we're currently on the chat detail screen
/// Returns false safely if route detection fails to prevent crashes
bool _isOnChatDetailScreen(BuildContext? context) {
  if (context == null || !context.mounted) return false;

  try {
    // Try to get GoRouter from the context
    final router = GoRouter.maybeOf(context);
    if (router == null) return false;

    // Safely access the current route
    try {
      final config = router.routerDelegate.currentConfiguration;
      if (config.matches.isEmpty) return false;

      // Try to get location from matches
      final lastMatch = config.matches.lastOrNull;
      if (lastMatch != null) {
        final location = lastMatch.matchedLocation;
        if (location.isNotEmpty) {
          return location == AppConstants.chatScreenRoute ||
              location.startsWith(AppConstants.chatScreenRoute);
        }
      }

      // Fallback: try URI path
      try {
        final path = config.uri.path;
        if (path.isNotEmpty) {
          return path == AppConstants.chatScreenRoute ||
              path.startsWith(AppConstants.chatScreenRoute);
        }
      } catch (e) {
        // URI access failed, ignore
      }
    } catch (e) {
      // Configuration access failed, return false safely
      return false;
    }
  } catch (e) {
    // Any error - return false to prevent crash
    return false;
  }

  return false;
}
