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
import 'package:sovangels/utils/helper/debouncing.dart';

final AppDebouncer _debouncer = AppDebouncer(milliseconds: 500);

void emergencySnackBar({
  required BuildContext context,
  required String title,
  String message = '',
  SnackbarType type = SnackbarType.success,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final SosController controller = Get.find();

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
                onTap: () {
                  sendEmergencyAlert(context);
                },
                child: Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: AppColors.black,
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

  _debouncer.run(() {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      controller.isSnackBarActive.value = true;
      // Save status to local storage
      controller.saveEmergencySnackBarStatus(true);
    }
  });
}
