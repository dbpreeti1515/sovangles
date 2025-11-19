import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class ChatDetailScreenController extends GetxController {
  final TextEditingController messageController = TextEditingController();
  void reportUser(BuildContext context) {
    // TODO: Implement report functionality
    showModalBottomSheet(
      backgroundColor: AppColors.white,
      enableDrag: true,
      useSafeArea: true,
      barrierColor: AppColors.black.withAlpha((0.5 * 255).round()),
      context: context,
      builder: (context) => ReportUserBottomSheet(),
    );
  }

  void blockUser(BuildContext context) {
    // TODO: Implement block functionality
    showDialog(context: context, builder: (context) => BlockUserDialog());
  }
}

class ReportUserBottomSheet extends StatelessWidget {
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizer.w(18)),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(sizer.w(20)),
          child: Column(
            children: [
              AppText(
                text: 'Report User',
                fontSize: sizer.w(16),
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
              SizedBox(height: sizer.h(20)),
              Align(
                alignment: AlignmentGeometry.centerLeft,
                child: AppText(
                  text: 'Reason for Report',
                  fontSize: sizer.w(12),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: sizer.h(8)),
              AppTextfield(maxLines: 2, hintText: 'write your reason here ...'),
              SizedBox(height: 10),
              AppText(
                textAlign: TextAlign.center,
                fontSize: sizer.w(10),
                color: AppColors.grey1,
                text:
                    'Reports are confidential. Our team will review the information you provide and take appropriate action.',
              ),
              SizedBox(height: sizer.h(20)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ReusableButton(
                      onTap: () => context.pop(),
                      height: sizer.h(44),
                      text: AppStrings.cancel(context),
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
                      onTap: () => context.pop(),
                      height: sizer.h(44),
                      text: 'Report User',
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
    );
  }
}

class BlockUserDialog extends StatelessWidget {
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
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
              padding: EdgeInsets.all(sizer.w(14)),
              decoration: BoxDecoration(
                color: AppColors.red.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(sizer.w(50)),
              ),
              child: Icon(Icons.block, size: sizer.w(36), color: AppColors.red),
            ),

            SizedBox(height: sizer.h(16)),

            // Title
            AppText(
              text: 'Block User',
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              fontSize: sizer.w(20),
            ),

            SizedBox(height: sizer.h(8)),

            // Message
            AppText(
              text: 'Are you sure you want to block this user?',
              fontWeight: FontWeight.w400,
              color: AppColors.grey1,
              fontSize: sizer.w(14),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: sizer.h(24)),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ReusableButton(
                    text: AppStrings.cancel(context),
                    buttonColor: AppColors.grey1.withAlpha((0.1 * 255).round()),
                    textColor: AppColors.grey1,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: sizer.w(8),
                    borderColor: AppColors.grey1.withAlpha((0.3 * 255).round()),
                    height: sizer.h(44),
                    onTap: () => context.pop(),
                  ),
                ),
                SizedBox(width: sizer.w(12)),
                Expanded(
                  child: ReusableButton(
                    text: 'Block User',
                    buttonColor: AppColors.red,
                    textColor: AppColors.white,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w600,
                    borderRadius: sizer.w(8),
                    borderColor: AppColors.red,
                    height: sizer.h(44),
                    onTap: () {
                      context.pop();
                      Fluttertoast.showToast(msg: 'User blocked successfully');
                      context.pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
