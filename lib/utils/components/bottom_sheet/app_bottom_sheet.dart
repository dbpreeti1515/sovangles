import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class AppBottomSheet {
  static void showDeleteAccountBottomSheet(
    BuildContext context, {
    Function()? submitTap,
    String? title,
    String? message,
    String? alertNote,
    bool isButtons = true,
    String? imageUrl,
  }) {
    final sizer = AppSizer(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(30))),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: sizer.w(20),
              horizontal: sizer.w(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Icon(
                      CupertinoIcons.xmark_circle,
                      color: AppColors.black,
                      size: sizer.w(30),
                    ),
                  ),
                ),
                SizedBox(height: sizer.w(10)),
                imageUrl != null
                    ? SvgPicture.asset(
                        imageUrl,
                        width: sizer.w(52),
                        height: sizer.h(52),
                        fit: BoxFit.scaleDown,
                      )
                    : SizedBox.shrink(),
                imageUrl != null
                    ? SizedBox(height: sizer.w(10))
                    : SizedBox.shrink(),
                title != null
                    ? AppText(
                        text: title,
                        fontSize: sizer.w(20),
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        textAlign: TextAlign.center,
                      )
                    : SizedBox.shrink(),
                title != null
                    ? SizedBox(height: sizer.w(5))
                    : SizedBox.shrink(),
                message != null
                    ? AppText(
                        text: message,
                        fontSize: sizer.w(16),
                        color: isButtons ? AppColors.black : AppColors.primary,
                        fontWeight: isButtons
                            ? FontWeight.w600
                            : FontWeight.w400,
                        textAlign: TextAlign.center,
                      )
                    : SizedBox.shrink(),
                message != null
                    ? SizedBox(height: sizer.w(24))
                    : SizedBox.shrink(),
                isButtons
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Remove',
                              onPressed: submitTap,
                              color: AppColors.redButton,
                              textColor: AppColors.white,
                              borderRadius: sizer.w(8),
                              width: sizer.w(175),
                              height: sizer.h(48),
                            ),
                          ),
                          SizedBox(width: sizer.w(12)),
                          Expanded(
                            child: AppButton(
                              text: 'No',
                              onPressed: () {
                                context.pop();
                              },
                              color: AppColors.white,
                              textColor: AppColors.shelterGrey,
                              borderColor: AppColors.shelterGrey,
                              borderRadius: sizer.w(8),
                              width: sizer.w(175),
                              height: sizer.h(48),
                            ),
                          ),
                        ],
                      )
                    : SizedBox.shrink(),
                SizedBox(height: sizer.w(.05)),
              ],
            ),
          ),
        );
      },
    );
  }
}
