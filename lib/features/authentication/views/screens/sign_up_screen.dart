import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';

import '../../../../utils/constants/app_sizer.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: sizer.h(15.72),
                  bottom: sizer.h(7),
                ),
                child: Center(
                  child: Image.asset(AppImagesPng.logo, width: sizer.w(112)),
                ),
              ),
              Container(
                height: sizer.h(690),
                decoration: BoxDecoration(
                  color: AppColors.white1,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sizer.w(20)),
                    topRight: Radius.circular(sizer.w(20)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: sizer.h(30),
                        left: sizer.w(30),
                        right: sizer.w(30),
                      ),
                      child: Column(
                        children: [
                          AppText(
                            textAlign: TextAlign.center,
                            text: AppStrings.createYourAccount,
                            fontSize: sizer.w(24),
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: sizer.h(5)),
                          AppText(
                            text: AppStrings.signupDesc,
                            textAlign: TextAlign.center,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey1,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(sizer.w(20)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.fullName,
                            fontSize: sizer.w(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.h(5)),
                          AppTextfield(
                            keyboardType: TextInputType.name,
                            controller: signUpController.nameController,
                            hintText: AppStrings.enterFullName,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: sizer.h(16),
                                bottom: sizer.h(16),
                                left: sizer.w(20),
                                right: sizer.w(12),
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.userIcon,
                                width: sizer.w(20),
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(8)),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.phoneNum,
                            fontSize: sizer.w(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.h(5)),
                          AppTextfield(
                            keyboardType: TextInputType.phone,
                            controller: signUpController.phoneController,
                            hintText: AppStrings.enterPhoneNum,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: sizer.h(16),
                                bottom: sizer.h(16),
                                left: sizer.w(20),
                                right: sizer.w(12),
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.callIcon,
                                width: sizer.w(20),
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(8)),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.email,
                            fontSize: sizer.w(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.h(5)),
                          AppTextfield(
                            keyboardType: TextInputType.emailAddress,
                            controller: signUpController.emailController,
                            hintText: AppStrings.enterEmail,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: sizer.h(16),
                                bottom: sizer.h(16),
                                left: sizer.w(20),
                                right: sizer.w(12),
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.mailIcon,
                                width: sizer.w(20),
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(8)),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.password,
                            fontSize: sizer.w(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.h(5)),
                          Obx(
                            () => AppTextfield(
                              controller: signUpController.passwordController,
                              hintText: AppStrings.enterPassword,
                              keyboardType: TextInputType.visiblePassword,
                              obscureText:
                                  signUpController.obscurePassword.value,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(
                                  top: sizer.h(16),
                                  bottom: sizer.h(16),
                                  left: sizer.w(20),
                                  right: sizer.w(12),
                                ),
                                child: SvgPicture.asset(
                                  AppSvgs.lockIcon,
                                  width: sizer.w(20),
                                ),
                              ),
                              suffixIcon: GestureDetector(
                                onTap: () =>
                                    signUpController.togglePasswordVisibility(),
                                child: Icon(
                                  signUpController.obscurePassword.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.grey1,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: sizer.h(12)),
                          Row(
                            children: [
                              Checkbox(
                                value: false,
                                onChanged: (value) {},
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              AppText(
                                text: AppStrings.agreeWith,
                                fontWeight: FontWeight.w500,
                                fontSize: sizer.w(12),
                                color: AppColors.grey1,
                              ),
                              AppText(
                                text: AppStrings.termsAndConditions,
                                fontWeight: FontWeight.w500,
                                fontSize: sizer.w(12),
                                color: AppColors.shelterBlack,
                                textDecoration: TextDecoration.underline,
                              ),
                            ],
                          ),
                          SizedBox(height: sizer.h(42)),
                          AppButton(
                            height: sizer.h(44),
                            text: AppStrings.createAccount,
                            color: AppColors.goldenAmber,
                            textColor: AppColors.white,
                            borderRadius: sizer.w(8),
                            onPressed: () {
                              context.push(AppConstants.verifyOtpRoute1);
                            },
                          ),
                          SizedBox(height: sizer.h(12)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                text: AppStrings.haveAnAccount,
                                fontWeight: FontWeight.w500,
                                fontSize: sizer.w(14),
                                color: AppColors.grey1,
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.go(AppConstants.loginRoute);
                                },
                                child: AppText(
                                  text: AppStrings.login,
                                  fontWeight: FontWeight.w500,
                                  fontSize: sizer.w(14),
                                  color: AppColors.goldenAmber,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
