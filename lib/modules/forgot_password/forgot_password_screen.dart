import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_button.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/core/utils/app_textfield.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: () => context.pop(),
          child: SvgPicture.asset(AppSvgs.arrow_left),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: appSizer.h(20)),
                AppText(
                  text: 'Forgot Password?',
                  fontWeight: FontWeight.w700,
                  fontSize: appSizer.w(20),
                  color: AppColors.primary,
                ),
                SizedBox(height: appSizer.h(5)),
                AppText(
                  text: AppStrings.forgotDesc,
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey1,
                ),
                SizedBox(height: appSizer.h(15)),
                AppText(
                  text: 'Enter Registered Phone Number',
                  fontSize: appSizer.w(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.shelterBlack,
                ),
                SizedBox(height: appSizer.h(5)),
                AppTextfield(
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(
                      top: appSizer.h(16),
                      bottom: appSizer.h(16),
                      left: appSizer.w(20),
                      right: appSizer.w(12),
                    ),
                    child: SvgPicture.asset(
                      AppSvgs.callIcon,
                      width: appSizer.w(20),
                    ),
                  ),
                  hintText: 'Enter Phone Number',
                ),
                SizedBox(height: appSizer.h(394)),
                AppButton(
                  onTap: () {
                    context.push(AppConstants.verifyOtpRoute2);
                  },
                  text: 'Send OTP',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
