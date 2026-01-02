import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/enums.dart';
import 'package:sovangels/utils/helper/context_helper.dart';

import '../../../../utils/components/snackbar/app_snackbar.dart';

void emergencySnackBar({
  BuildContext? context,
  required String title,
  String message = '',
  SnackbarType type = SnackbarType.success,
}) {
  // Get safe context - will try multiple sources
  final safeContext = ContextHelper.getSafeContext(context);
  final controller = Get.find<SosController>();

  if (Get.find<SosController>().suppressSnackBar.value) {
    log('🚫 Snackbar blocked globally');
    return;
  }

  // ?.showSnackBar(
  // SnackBar(
  // content: Text(title),
  // behavior: SnackBarBehavior.floating,
  // duration: const Duration(days: 1),
  // ),
  // );  rootScaffoldMessengerKey.currentState

  // if (isOnChatDetailScreen(safeContext)) {
  //   log('🚫 Snackbar blocked on ChatDetailScreen');
  //   return;
  // }


  if (safeContext == null) {
    // If no context available, try to get controller and save status
    // The snackbar will be restored when context becomes available
    try {
      final SosController controller = Get.find();
      controller.isSnackBarActive.value = true;
    } catch (e) {
      // Controller might not be registered yet
    }
    return;
  }

  final width = MediaQuery.sizeOf(safeContext).width;
  // SosController controller;
  //
  // try {
  //   controller = Get.find<SosController>();
  // } catch (e) {
  //   // If controller not found, return early
  //   return;
  // }

  // Create snackbar with captured context for tap handler
  final snackBar = SnackBar(

    dismissDirection: DismissDirection.none,
    content: Center(
      child: Container(
        width: width * 0.8,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: width * 0.1,
                child: Lottie.asset(
                  AppJsonImage.emergency,
                  width: width * 0.1,
                  height: width * 0.1,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Title
                      AppText(
                        text: title,
                        fontSize: AppSizer.width * 0.038,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black,
                      ),
                      if (message.isNotEmpty) ...[
                        const SizedBox(height: 4), // Small gap
                        AppText(
                          text: message,
                          fontSize: AppSizer.width * 0.03,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // Always get fresh context when tapped to handle navigation between screens
                  // ContextHelper will try multiple sources to find a valid context
                  BuildContext? tapContext = ContextHelper.getSafeContext();

                  // If still null, try with controller's context as fallback
                  if (tapContext == null && controller.context != null) {
                    tapContext = ContextHelper.getSafeContext(
                      controller.context,
                    );
                  }

                  // If still null, try with captured safeContext as last resort
                  tapContext ??= ContextHelper.getSafeContext(safeContext);

                  if (tapContext != null) {
                    // Update controller's context with the fresh one
                    controller.context = tapContext;
                    sendEmergencyAlert(tapContext);
                  } else {
                    // Log error if no context found
                    debugPrint(
                      'Emergency snackbar: No valid context found for tap',
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    backgroundColor: AppColors.white,
    duration: const Duration(days: 1),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
    margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
    padding: EdgeInsets.zero,
    elevation: 6,
  );

  // Show snackbar immediately - no debounce delay for immediate display
  // Use a very short delay only to ensure context is ready
  Future.delayed(const Duration(milliseconds: 50), () {
    _showSnackbarWithContext(snackBar, controller, safeContext);
  });
}

void _showSnackbarWithContext(
  SnackBar snackBar,
  SosController controller,
  BuildContext? originalContext,
) {
  // Always get fresh context - this will work on any screen
  BuildContext? contextToUse = ContextHelper.getSafeContext();

  // If no context found, try with the original context
  contextToUse ??= ContextHelper.getSafeContext(originalContext);

  // If still no context, try one more time after a delay
  if (contextToUse == null) {
    Future.delayed(const Duration(milliseconds: 200), () {
      final delayedContext = ContextHelper.getSafeContext();
      if (delayedContext != null) {
        controller.context = delayedContext;
        ContextHelper.showSnackBar(snackBar, delayedContext);
        controller.isSnackBarActive.value = true;
      } else {
        // Save status even if we can't show snackbar now
        controller.isSnackBarActive.value = true;
      }
    });
    return;
  }

  // Context found - show snackbar and update controller
  controller.context = contextToUse;
  // Store the context where snackbar is shown for later hiding
  final scaffoldMessenger = ScaffoldMessenger.of(contextToUse);
  scaffoldMessenger.showSnackBar(snackBar);
  controller.isSnackBarActive.value = true;
  // Save status to local storage
  // Note: The dialog will be automatically shown by the controller
  // after the snackbar is displayed (handled in sos_controller.dart)
}
