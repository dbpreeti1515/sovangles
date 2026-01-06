import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/features/sos_section/snackbar_helper/global_draggable_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

Widget emergencySnackBarUI({required String title}) {
  return LayoutBuilder(
    builder: (context, sizer) {
      final AppSizer sizer = AppSizer(context);
      return Container(
        width: sizer.w(351),
        padding: EdgeInsets.symmetric(
          vertical: sizer.w(2),
          horizontal: sizer.w(1),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sizer.w(15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: sizer.w(8)),
                SizedBox(
                  height: sizer.w(40),
                  width: sizer.w(40),
                  child: Lottie.asset(
                    AppJsonImage.emergency,
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: sizer.w(8)),
                AppText(
                  text: title,
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                  maxLines: 1,
                ),
              ],
            ),

            IconButton(
              icon: const Icon(Icons.keyboard_arrow_up),
              onPressed: () {
                // Dismiss the snackbar and open the alert details dialog
                // via the controller to ensure singleton dialog behavior.
                GlobalDraggableSnackBar.dismiss();
                final SosController controller =
                    Get.isRegistered<SosController>()
                        ? Get.find<SosController>()
                        : Get.put(SosController());
                controller.openAlertDetailsDialog(context);
              },
            ),
          ],
        ),
      );
    },
  );
}
