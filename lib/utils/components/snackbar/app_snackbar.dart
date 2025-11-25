import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/helper/debouncing.dart';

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
                    // maxLines: 1,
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
      const Duration(seconds: 2),
    ).then((_) => overlayEntry.remove());
  }

  // ------------------------------- Special Snack Bar -------------------------------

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
