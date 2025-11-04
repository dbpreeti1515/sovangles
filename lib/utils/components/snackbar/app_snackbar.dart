import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/constants/enums.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/helper/debouncing.dart';
import 'package:sovangels/features/sos_section/views/screens/sos_screen.dart';

final AppDebouncer _debouncer = AppDebouncer(milliseconds: 500);
final AppDebouncer _toastDebouncer = AppDebouncer(milliseconds: 1000);

class AppSnackBar {
  // ------------------------------- Success Snack Bar -------------------------------
  static void showSnackbar({
    required BuildContext context,
    required String message,
  }) {
    final mq = MediaQuery.of(context).size;
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: mq.height * 0.125,
        left: mq.width * 0.05,
        right: mq.width * 0.05,
        child: Material(
          color: Colors.transparent,
          child: Container(
            height: mq.width * 0.14,
            decoration: BoxDecoration(
              color: AppColors.white1,
              borderRadius: BorderRadius.circular(mq.width * 0.025),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: mq.width * 0.025,
                  decoration: BoxDecoration(
                    color: AppColors.goldenAmber,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(mq.width * 0.025),
                      bottomLeft: Radius.circular(mq.width * 0.025),
                    ),
                  ),
                ),
                SizedBox(width: mq.width * 0.025),
                Container(
                  width: mq.width * 0.05,
                  height: mq.width * 0.05,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  child: SvgPicture.asset(AppSvgs.tickIcon),
                ),
                SizedBox(width: mq.width * 0.035),
                Expanded(
                  child: AppText(
                    text: message,
                    fontSize: mq.width * 0.037,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Insert the overlay
    overlay.insert(overlayEntry);

    // Auto remove after 3 seconds
    Future.delayed(
      const Duration(seconds: 3),
    ).then((_) => overlayEntry.remove());
  }

  // ------------------------------- Special Snack Bar -------------------------------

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
