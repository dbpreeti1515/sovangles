import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/validators/validators.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(25)),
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
                SizedBox(height: appSizer.h(25)),
                AppText(
                  text: 'Enter Registered Phone Number',
                  fontSize: appSizer.w(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.shelterBlack,
                ),
                SizedBox(height: appSizer.h(10)),
                AppTextfield(
                  validator: Validator.validateContactNo,
                  maxLines: 1,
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

                // SizedBox(height: appSizer.h(394)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(25),
            vertical: appSizer.h(25),
          ),
          child: AppButton(
            textColor: AppColors.white,
            color: AppColors.goldenAmber2,
            borderColor: AppColors.goldenAmber2,
            borderRadius: 10,
            fontSize: appSizer.w(16),
            fontWeight: FontWeight.w700,
            height: appSizer.h(50),

            onPressed: () {
              context.push(AppConstants.verifyOtpRoute2);
            },
            text: 'Send OTP',
          ),
        ),
      ),
    );
  }
}
