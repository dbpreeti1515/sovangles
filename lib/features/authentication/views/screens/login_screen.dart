import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/routes/app_constants.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/constants/app_svgs.dart';
import '../../../../utils/components/buttons/app_button.dart';
import '../../../../utils/components/text/app_text.dart';
import '../../../../utils/components/textfields/app_textfield.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: sizer.h(71)),
            Align(
              alignment: Alignment.topCenter,
              child: Image.asset(AppImagesPng.logo, width: sizer.w(112)),
            ),
            SizedBox(height: sizer.h(7)),
            Container(
              // width: w,
              height: sizer.h(690),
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
                    padding: EdgeInsets.only(top: sizer.h(30)),
                    child: Column(
                      children: [
                        AppText(
                          textAlign: TextAlign.center,
                          text: AppStrings.welcomeBack,
                          fontSize: sizer.w(24),
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                        SizedBox(height: sizer.h(5)),
                        AppText(
                          text: AppStrings.loginDesc,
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
                          text: AppStrings.phoneNum,
                          fontSize: sizer.w(13),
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
                          text: AppStrings.password,
                          fontSize: sizer.w(13),
                          fontWeight: FontWeight.w600,
                          color: AppColors.shelterBlack,
                        ),
                        SizedBox(height: sizer.h(5)),
                        Obx(
                          () => AppTextfield(
                            maxLines: 1,
                            controller: passwordController,
                            hintText: AppStrings.enterPassword,
                            keyboardType: TextInputType.visiblePassword,
                            obscureText: signUpController.obscurePassword.value,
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
                        SizedBox(height: sizer.h(5)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(),
                            GestureDetector(
                              onTap: () {
                                context.push(AppConstants.forgotPassword);
                              },
                              child: AppText(
                                text: 'Forgot Password?',
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: sizer.h(236)),
                        AppButton(
                          text: AppStrings.login,
                          borderRadius: sizer.w(8),
                          color: AppColors.goldenAmber2,
                          textColor: AppColors.white,
                          fontWeight: FontWeight.w700,
                          height: sizer.h(44),
                          onPressed: () {
                            context.push(AppConstants.locationAccesRoute);
                          },
                        ),
                        SizedBox(height: sizer.h(12)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppText(
                              text: "Don't ${AppStrings.haveAnAccount}",
                              fontWeight: FontWeight.w500,
                              fontSize: sizer.w(14),
                              color: AppColors.grey1,
                            ),
                            GestureDetector(
                              onTap: () {
                                context.go(AppConstants.signupRoute);
                              },
                              child: AppText(
                                text: AppStrings.signup,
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
    );
  }
}
