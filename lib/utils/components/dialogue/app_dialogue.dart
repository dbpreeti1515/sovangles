import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class AppDialogue {
  // ------------------------------- Success Dialogue -------------------------------
  static void helpAndSupportDialog(
    BuildContext context, {
    required Function() onTap,
    String? title,
    String? description,
    String? buttonText,
  }) {
    final sizer = AppSizer(context);
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: EdgeInsets.symmetric(
            horizontal: 20,
          ), // controls outer padding
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sizer.w(16)),
          ),
          child: Container(
            width: sizer.w(370),
            height: sizer.h(350),
            alignment: Alignment.center,
            padding: EdgeInsets.all(sizer.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppSvgs.appLogo,
                  width: sizer.w(172),
                  height: sizer.h(97),
                ),
                SizedBox(height: sizer.h(10)),
                Divider(
                  color: AppColors.greyBorder,
                  thickness: 1,
                  indent: sizer.w(50),
                  endIndent: sizer.w(50),
                ),
                SizedBox(height: sizer.h(10)),
                AppText(
                  text: title ?? AppStrings.thankYouForReachingOut(context),
                  fontSize: sizer.w(20),
                  color: AppColors.shelterBlack,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: sizer.h(8)),
                AppText(
                  text:
                      description ??
                      AppStrings.weHaveReceivedYourMessageAndWillGetBackToYouSoonYourFeedbackIsImportantToUs(
                        context,
                      ),
                  fontSize: sizer.w(14),
                  color: AppColors.greyText,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: sizer.h(17)),
                ReusableButton(
                  text: buttonText ?? AppStrings.returnToHome(context),
                  onTap: onTap,
                  height: sizer.h(44),
                  borderRadius: sizer.w(10),
                  textColor: AppColors.white,
                  fontSize: sizer.w(16),
                  fontWeight: FontWeight.w600,
                  borderColor: AppColors.goldenAmber2,
                  buttonColor: AppColors.goldenAmber2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
