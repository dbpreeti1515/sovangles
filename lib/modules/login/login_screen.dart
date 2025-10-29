import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/appImage_png.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/modules/sign_up/signup_controller.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_svgs.dart';
import '../../core/utils/app_button.dart';
import '../../core/utils/app_text.dart';
import '../../core/utils/app_textfield.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.primary,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: appSizer.h(71)),
              Align(
                alignment: Alignment.topCenter,
                child: Image.asset(AppImagesPng.logo, width: w * 0.27),
              ),
              SizedBox(height: appSizer.h(7)),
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
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: w * 0.07,
                        left: w * 0.07,
                        right: w * 0.07,
                      ),
                      child: Column(
                        children: [
                          AppText(
                            textAlign: TextAlign.center,
                            text: AppStrings.welcomeBack,
                            fontSize: w * 0.059,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: appSizer.h(5)),
                          AppText(
                            text: AppStrings.loginDesc,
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
                            text: AppStrings.phoneNum,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          AppTextfield(
                            keyboardType: TextInputType.phone,
                            controller: phoneController,
                            maxLines: 1,
                            hintText: AppStrings.enterPhoneNum,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(
                                top: appSizer.h(16),
                                bottom: appSizer.h(16),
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
                            text: AppStrings.password,
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w600,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: 5),
                          Obx(
                            () => AppTextfield(
                              maxLines: 1,
                              controller: passwordController,
                              hintText: AppStrings.enterPassword,
                              keyboardType: TextInputType.visiblePassword,
                              obscureText:
                                  signUpController.obscurePassword.value,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(
                                  top: appSizer.h(16),
                                  bottom: appSizer.h(16),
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
                          SizedBox(height: appSizer.h(5)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(),
                              GestureDetector(
                                onTap: () {
                                  context.push(AppConstants.phoneSendOtpRoute);
                                },
                                child: AppText(
                                  text: 'Forgot Password?',
                                  fontSize: appSizer.w(14),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: appSizer.h(236)),
                          AppButton(
                            text: AppStrings.login,
                            borderRadius: 10,
                            borderColor: AppColors.goldenAmber2,
                            color: AppColors.goldenAmber2,
                            textColor: AppColors.white,
                            fontSize: w * 0.0348,
                            fontWeight: FontWeight.w700,
                            height: appSizer.h(50),
                            width: w,
                            onPressed: () {
                              context.push(AppConstants.tabBarRoute);
                            },
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                text: "Don't ${AppStrings.haveAnAccount}",
                                fontWeight: FontWeight.w500,
                                fontSize: w * 0.0348,
                                color: AppColors.grey1,
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(AppConstants.signupRoute);
                                },
                                child: AppText(
                                  text: AppStrings.signup,
                                  fontWeight: FontWeight.w500,
                                  fontSize: w * 0.0348,
                                  color: AppColors.goldenAmber,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: appSizer.h(35)),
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
