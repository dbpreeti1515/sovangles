import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class SosController extends GetxController {
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;
  final isSnackBarActive = false.obs;

  // Observable variable for emergency count
  final RxInt _emergencyCount = 0.obs;
  final RxInt _nearbyUsersCount = 12.obs;
  final RxInt _emergencyContactsCount = 3.obs;
  final RxInt _emergencyTime = 30.obs;

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;

  void cancelSOSAlert(BuildContext context, {VoidCallback? onTapYes}) {
    AppSizer sizer = AppSizer(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(sizer.w(20)),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(CupertinoIcons.xmark_circle),
                  ),
                ),
                AppText(
                  textAlign: TextAlign.center,
                  text: AppStrings.iAmSafeDescription(context),
                  fontSize: sizer.w(16),
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: sizer.h(20)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ReusableButton(
                        onTap: () => context.pop(),
                        height: sizer.h(44),
                        text: AppStrings.no(context),
                        textColor: AppColors.shelterBlack,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(8),
                        borderColor: AppColors.locaionWhite,
                        buttonColor: AppColors.white2,
                      ),
                    ),
                    SizedBox(width: sizer.w(12)),
                    Expanded(
                      child: ReusableButton(
                        onTap: onTapYes,
                        height: sizer.h(44),
                        text: AppStrings.yes(context),
                        textColor: AppColors.white,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(8),
                        borderColor: AppColors.goldenAmber,
                        buttonColor: AppColors.goldenAmber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
