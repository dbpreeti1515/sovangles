import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/sos_section/snackbar_helper/global_draggable_snackbar.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart';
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
                GlobalDraggableSnackBar.dismiss();
                sendEmergencyAlert(context);
              },
            ),
          ],
        ),
      );
    },
  );
}

// void _showSnackbarWithContext(
//   SnackBar snackBar,
//   SosController controller,
//   BuildContext originalContext,
// ) {
//   // Always get fresh context - this will work on any screen
//   // BuildContext? contextToUse = ContextHelper.getSafeContext();

//   // If no context found, try with the original context
//   // contextToUse ??= ContextHelper.getSafeContext(originalContext);

//   // If still no context, try one more time after a delay
//   // if (contextToUse == null) {
//   //   Future.delayed(const Duration(milliseconds: 200), () {
//   //     // final delayedContext = ContextHelper.getSafeContext();
//   //     if (delayedContext != null) {
//   //       // controller.context = delayedContext;
//   //       ContextHelper.showSnackBar(snackBar, delayedContext);
//   //       controller.isSnackBarActive.value = true;
//   //     } else {
//   //       // Save status even if we can't show snackbar now
//   //       controller.isSnackBarActive.value = true;
//   //     }
//   //   });
//   //   return;
//   // }

//   // Context found - show snackbar and update controller
//   // controller.context = contextToUse;
//   // Store the context where snackbar is shown for later hiding
//   final scaffoldMessenger = ScaffoldMessenger.of(originalContext);
//   scaffoldMessenger.showSnackBar(snackBar);
//   controller.isSnackBarActive.value = true;
// }
