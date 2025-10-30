import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/enums.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/core/utils/helper/debouncing.dart';
import 'package:sovangels/modules/tab_bar_controller/sos/views/screens/sos_screen.dart';

final AppDebouncer _debouncer = AppDebouncer(milliseconds: 500);
final AppDebouncer _toastDebouncer = AppDebouncer(milliseconds: 1000);

class AppSnackBar {
  static void specialSnackBar({
    required BuildContext context,
    required String title,
    String message = '',
    SnackbarType type = SnackbarType.success,
  }) {
    final width = MediaQuery.sizeOf(context).width;

    // Determine the color and icon based on the type

    final snackBar = SnackBar(
      content: Center(
        child: Container(
          width: width * 0.8,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Leading Colored Bar
                SizedBox(
                  width: width * 0.1,
                  child: Lottie.asset(
                    "assets/json/emergency.json",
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
                    Icons.arrow_forward_ios_sharp,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.white,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      margin: EdgeInsets.only(left: 10, right: 10, bottom: 10),
      padding: EdgeInsets.zero,
      elevation: 6,
    );

    _debouncer.run(() {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    });
  }

  static void showToast({
    String message = 'Some thing went wrong. Please try again later.',
  }) {
    _toastDebouncer.run(() {
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.white,
        textColor: Colors.black,
        fontSize: AppSizer.width * 0.03,
      );
    });
  }
}
