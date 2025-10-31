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

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.primary,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: h * 0.08),
              Align(
                alignment: Alignment.topCenter,
                child: Image.asset(AppImagesPng.logo, width: w * 0.27),
              ),
              SizedBox(height: h * 0.008),
              Container(
                width: w,
                decoration: BoxDecoration(
                  color: AppColors.white1,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: w * 0.04,
                        left: w * 0.07,
                        right: w * 0.07,
                      ),
                      child: Column(
                        children: [
                          AppText(
                            textAlign: TextAlign.center,
                            text: AppStrings.createYourAccount,
                            fontSize: w * 0.059,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: appSizer.h(5)),
                          AppText(
                            text: AppStrings.signupDesc,
                            textAlign: TextAlign.center,
                            fontSize: w * 0.0348,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey1,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(w * 0.049),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.fullName,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          AppTextfield(
                            keyboardType: TextInputType.name,
                            controller: nameController,
                            hintText: AppStrings.enterFullName,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: h * 0.0183,
                                bottom: h * 0.0183,
                                left: w * 0.0497,
                                right: w * 0.02985,
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.userIcon,
                                width: w * 0.0497,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.phoneNum,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          AppTextfield(
                            keyboardType: TextInputType.phone,
                            controller: phoneController,
                            hintText: AppStrings.enterPhoneNum,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: h * 0.0183,
                                bottom: h * 0.0183,
                                left: w * 0.0497,
                                right: w * 0.02985,
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.callIcon,
                                width: w * 0.0497,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.email,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          AppTextfield(
                            keyboardType: TextInputType.emailAddress,
                            controller: emailController,
                            hintText: AppStrings.enterEmail,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: h * 0.0183,
                                bottom: h * 0.0183,
                                left: w * 0.0497,
                                right: w * 0.02985,
                              ),
                              child: SvgPicture.asset(
                                AppSvgs.mailIcon,
                                width: w * 0.0497,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          AppText(
                            textAlign: TextAlign.start,
                            text: AppStrings.password,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          Obx(
                            () => AppTextfield(
                              controller: passwordController,
                              hintText: AppStrings.enterPassword,
                              keyboardType: TextInputType.visiblePassword,
                              obscureText:
                                  signUpController.obscurePassword.value,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(
                                  top: h * 0.0183,
                                  bottom: h * 0.0183,
                                  left: w * 0.0497,
                                  right: w * 0.02985,
                                ),
                                child: SvgPicture.asset(
                                  AppSvgs.lockIcon,
                                  width: w * 0.0497,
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
                          SizedBox(height: 12),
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
                                fontSize: w * 0.02985,
                                color: AppColors.grey1,
                              ),
                              AppText(
                                text: AppStrings.termsAndConditions,
                                fontWeight: FontWeight.w500,
                                fontSize: w * 0.02985,
                                color: AppColors.shelterBlack,
                                textDecoration: TextDecoration.underline,
                              ),
                            ],
                          ),
                          SizedBox(height: h * 0.048),
                          AppButton(
                            height: w * 0.13,
                            text: AppStrings.createAccount,
                            color: AppColors.goldenAmber,
                            textColor: AppColors.white,
                            borderRadius: w * 0.035,
                            onPressed: () {
                              context.push(AppConstants.verifyOtpRoute1);
                            },
                          ),
                          SizedBox(height: h * 0.0137),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                text: AppStrings.haveAnAccount,
                                fontWeight: FontWeight.w500,
                                fontSize: w * 0.0348,
                                color: AppColors.grey1,
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(AppConstants.loginRoute);
                                },
                                child: AppText(
                                  text: AppStrings.login,
                                  fontWeight: FontWeight.w500,
                                  fontSize: w * 0.0348,
                                  color: AppColors.goldenAmber,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: h * 0.04),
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
