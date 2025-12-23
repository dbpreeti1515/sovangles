import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

Future<void> sosCall(BuildContext context) async {
  final controller = Get.find<SosController>();
  await controller.sendEmergencyAlert();
  final snackbarContext = GoRouter.of(
    context,
  ).routerDelegate.navigatorKey.currentContext;
  final alertTitle = AppStrings.alertSentSuccessfully(context);

  context.pop();

  if (snackbarContext != null) {
    Future.delayed(const Duration(milliseconds: 200), () {
      emergencySnackBar(context: snackbarContext, title: alertTitle);
    });
  }
  await controller.shareCurrentLocationToWhatsApp();
}
