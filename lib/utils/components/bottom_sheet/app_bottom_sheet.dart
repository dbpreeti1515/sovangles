import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class AppBottomSheet {
  static void showCustomBottomSheet(
    BuildContext context, {
    Function()? submitTap,
    String? title,
    String? message,
    String? alertNote,
    bool isButtons = true,
    String? imageUrl,
    String? navigateTo,
    String? yesText,
    String? noText,
  }) {
    final sizer = AppSizer(context);

    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(30))),
      ),

      builder: (BuildContext sheetContext) {
        if (!isButtons) {
          Future.delayed(const Duration(seconds: 1), () {
            if (sheetContext.mounted) {
              if (navigateTo != null) {
                context.go(navigateTo);
              } else {
                Navigator.of(sheetContext).pop();
              }
            }
          });
        }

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
                    onTap: () => Navigator.of(sheetContext).pop(),
                    child: Icon(
                      CupertinoIcons.xmark_circle,
                      color: AppColors.black,
                      size: sizer.w(30),
                    ),
                  ),
                ),
                SizedBox(height: sizer.w(10)),

                if (imageUrl != null)
                  SvgPicture.asset(
                    imageUrl,
                    width: sizer.w(52),
                    height: sizer.h(52),
                    fit: BoxFit.scaleDown,
                  ),

                if (imageUrl != null) SizedBox(height: sizer.w(10)),

                if (title != null)
                  AppText(
                    text: title,
                    fontSize: sizer.w(20),
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    textAlign: TextAlign.center,
                  ),

                if (title != null) SizedBox(height: sizer.w(5)),

                if (message != null)
                  AppText(
                    text: message,
                    fontSize: sizer.w(16),
                    color: isButtons ? AppColors.black : AppColors.primary,
                    fontWeight: isButtons ? FontWeight.w600 : FontWeight.w400,
                    textAlign: TextAlign.center,
                  ),

                if (message != null) SizedBox(height: sizer.w(24)),

                if (isButtons)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: AppButton(
                          text: yesText ?? AppStrings.remove(context),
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
                          text: noText ?? AppStrings.no(context),
                          // ✅ Close using sheetContext
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          color: AppColors.white,
                          textColor: AppColors.shelterGrey,
                          borderColor: AppColors.shelterGrey,
                          borderRadius: sizer.w(8),
                          width: sizer.w(175),
                          height: sizer.h(48),
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: sizer.w(.05)),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showImageSourceBottomSheet(
    BuildContext context, {
    required Function()? cameraTap,
    required Function()? galleryTap,
  }) {
    final sizer = AppSizer(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(20))),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(sizer.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: AppText(
                    text: AppStrings.camera(context),
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: cameraTap,
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: AppText(
                    text: AppStrings.gallery(context),
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: galleryTap,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
