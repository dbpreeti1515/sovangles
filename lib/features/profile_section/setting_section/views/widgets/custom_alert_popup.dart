import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class CustomAlertPopup {
  static void showCustomAlertPopup({
    required BuildContext context,
    IconData? icon,
    String? title,
    String? description,
    String? onTapText,
    VoidCallback? onTap,
    bool isSingle = false,
  }) {
    final sizer = AppSizer(context);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(sizer.w(16)),
          ),
          child: Container(
            padding: EdgeInsets.all(sizer.w(24)),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(sizer.w(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: EdgeInsets.all(sizer.w(16)),
                  decoration: BoxDecoration(
                    color: AppColors.red.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(sizer.w(50)),
                  ),
                  child: Icon(
                    icon ?? Icons.logout,
                    size: sizer.w(32),
                    color: AppColors.red,
                  ),
                ),

                SizedBox(height: sizer.h(16)),

                // Title
                AppText(
                  text: title ?? "Alert",
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                  fontSize: sizer.w(20),
                ),

                SizedBox(height: sizer.h(8)),

                // Description
                AppText(
                  text: description ?? "",
                  fontWeight: FontWeight.w400,
                  color: AppColors.grey1,
                  fontSize: sizer.w(14),
                  textAlign: TextAlign.center,
                  maxLines: 5,
                ),

                SizedBox(height: sizer.h(24)),

                // Buttons
                Row(
                  children: [
                    isSingle
                        ? SizedBox.shrink()
                        : Expanded(
                            child: ReusableButton(
                              text: AppStrings.cancel(context),
                              buttonColor: AppColors.grey1.withAlpha(
                                (0.1 * 255).round(),
                              ),
                              textColor: AppColors.grey1,
                              fontSize: sizer.w(14),
                              fontWeight: FontWeight.w600,
                              borderRadius: sizer.w(8),
                              borderColor: AppColors.grey1.withAlpha(
                                (0.3 * 255).round(),
                              ),
                              height: sizer.h(44),
                              onTap: () => context.pop(),
                            ),
                          ),
                    SizedBox(width: sizer.w(12)),
                    Expanded(
                      child: ReusableButton(
                        text: onTapText ?? AppStrings.yes(context),
                        buttonColor: AppColors.red,
                        textColor: AppColors.white,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(8),
                        borderColor: AppColors.red,
                        height: sizer.h(44),
                        onTap: onTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
