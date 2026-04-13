import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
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
    bool isButtons = true,
    String? imageUrl,
    VoidCallback? onAutoDismissed,
    String? yesText,
    String? noText,
    dynamic isLoading = false,
    Function()? crossTap,
  }) {
    final sizer = AppSizer(context);

    showModalBottomSheet(
      context: context,
      useRootNavigator: true, // ✅ VERY IMPORTANT
      isDismissible: true,
      enableDrag: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizer.w(30))),
      ),
      builder: (sheetContext) {
        if (!isButtons) {
          _autoCloseSheet(sheetContext, onAutoDismissed);
        }

        return PopScope(
          canPop: false,
          child: SafeArea(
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
                      onTap:
                          crossTap ??
                          () {
                            if (Navigator.of(sheetContext).canPop()) {
                              Navigator.of(sheetContext).pop();
                            }
                          },
                      child: Icon(
                        CupertinoIcons.xmark_circle,
                        color: AppColors.black,
                        size: sizer.w(30),
                      ),
                    ),
                  ),

                  if (imageUrl != null)
                    SvgPicture.asset(
                      imageUrl,
                      width: sizer.w(52),
                      height: sizer.h(52),
                    ),

                  if (title != null)
                    AppText(
                      text: title,
                      fontSize: sizer.w(20),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      textAlign: TextAlign.center,
                    ),

                  if (message != null)
                    AppText(
                      text: message,
                      fontSize: sizer.w(16),
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w400,
                    ),
                  isButtons ? SizedBox(height: sizer.h(20)) : SizedBox(),
                  if (isButtons)
                    Row(
                      children: [
                        Expanded(
                          child: (isLoading is RxBool)
                              ? Obx(
                                  () => ReusableButton(
                                    text: yesText ?? AppStrings.remove(context),
                                    onTap: submitTap,
                                    buttonColor: AppColors.red,
                                    textColor: AppColors.white,
                                    borderRadius: sizer.w(8),
                                    width: sizer.w(175),
                                    height: sizer.h(48),
                                    isLoading: isLoading.value,
                                  ),
                                )
                              : ReusableButton(
                                  text: yesText ?? AppStrings.remove(context),
                                  onTap: submitTap,
                                  buttonColor: AppColors.red,
                                  textColor: AppColors.white,
                                  borderRadius: sizer.w(8),
                                  width: sizer.w(175),
                                  height: sizer.h(48),
                                  isLoading: isLoading is bool
                                      ? isLoading
                                      : false,
                                ),
                        ),
                        SizedBox(width: sizer.w(12)),
                        Expanded(
                          child: AppButton(
                            text: noText ?? AppStrings.no(context),
                            color: AppColors.white,
                            textColor: AppColors.shelterGrey,
                            borderColor: AppColors.shelterGrey,
                            borderRadius: sizer.w(8),
                            width: sizer.w(175),
                            height: sizer.h(48),
                            onPressed: () {
                              if (Navigator.of(sheetContext).canPop()) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> _autoCloseSheet(
    BuildContext sheetContext,
    VoidCallback? onAutoDismissed,
  ) async {
    await Future.delayed(const Duration(seconds: 2));

    if (!sheetContext.mounted) return;

    final navigator = Navigator.of(sheetContext, rootNavigator: true);

    if (navigator.canPop()) {
      navigator.pop();
      onAutoDismissed?.call(); // ✅ notify caller
    }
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
