import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class ReportBottomSheet {
  static void showReportBottomSheet(
    BuildContext context, {
    String? title,
    Function(String)? onReportTap,
  }) {
    showModalBottomSheet(
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      context: context,
      builder: (context) {
        AppSizer sizer = AppSizer(context);
        TextEditingController reasonController = TextEditingController();
        return SafeArea(
          child: Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: sizer.h(20),
                  horizontal: sizer.w(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      text: title ?? AppStrings.report(context),
                      fontSize: sizer.w(20),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),

                    SizedBox(height: sizer.h(20)),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        text: AppStrings.reasonForReport(context),
                        fontSize: sizer.w(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    SizedBox(height: sizer.h(8)),

                    AppTextfield(
                      controller: reasonController,
                      maxLines: 2,
                      hintText: AppStrings.writeYourReasonHere(context),
                    ),

                    SizedBox(height: 10),

                    AppText(
                      textAlign: TextAlign.center,
                      fontSize: sizer.w(10),
                      color: AppColors.grey1,
                      fontWeight: FontWeight.w400,
                      text: AppStrings.reportsAreConfidential(context),
                    ),

                    SizedBox(height: sizer.h(20)),

                    Row(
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
                            onTap: () {
                              context.pop();
                              AppSnackBar.showSnackbar(
                                context: context,
                                message: 'Report submited successfully',
                              );
                            },
                            height: sizer.h(44),
                            text: AppStrings.reportUser(context),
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
      },
    );
  }
}
