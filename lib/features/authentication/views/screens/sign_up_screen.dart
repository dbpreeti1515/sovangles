import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/helper/mobile_status_bar.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';
import 'package:sovangels/utils/validators/validators.dart';

import '../../../../utils/constants/app_sizer.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});
  final SignUpController signUpController = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: MobileStatusBar.darkBackgroundStyle,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: sizer.h(20)),
                Align(
                  alignment: Alignment.topCenter,
                  child: Image.asset(AppImagesPng.logo, width: sizer.w(100)),
                ),
                SizedBox(height: sizer.h(20)),
                Container(
                  constraints: BoxConstraints(minHeight: sizer.h(710)),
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
                              text: AppStrings.createYourAccount(context),
                              fontSize: sizer.w(24),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: sizer.h(5)),
                            AppText(
                              text: AppStrings.signupDesc(context),
                              textAlign: TextAlign.center,
                              fontSize: sizer.w(14),
                              fontWeight: FontWeight.w500,
                              color: AppColors.grey1,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          sizer.w(20),
                          sizer.w(20),
                          sizer.w(20),
                          sizer.h(30),
                        ),
                        child: Form(
                          key: signUpController.formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                textAlign: TextAlign.start,
                                text: AppStrings.fullName(context),
                                fontSize: sizer.w(13),
                                fontWeight: FontWeight.w600,
                                color: AppColors.shelterBlack,
                              ),
                              SizedBox(height: sizer.h(5)),
                              AppTextfield(
                                validator: (value) =>
                                    Validator.validateName(value, context),
                                keyboardType: TextInputType.name,
                                controller: signUpController.nameController,
                                hintText: AppStrings.enterFullName(context),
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
                                text: AppStrings.phoneNum(context),
                                fontSize: sizer.w(13),
                                fontWeight: FontWeight.w600,
                                color: AppColors.shelterBlack,
                              ),
                              SizedBox(height: sizer.h(5)),

                              PhoneFormField(
                                controller: signUpController.phoneController,
                                validator: PhoneValidator.compose([
                                  PhoneValidator.required(
                                    context,
                                    errorText:
                                        AppStrings.pleaseEnterValidContactNo(
                                          context,
                                        ),
                                  ),
                                  PhoneValidator.validMobile(
                                    context,
                                    errorText:
                                        AppStrings.pleaseEnterValidContactNo(
                                          context,
                                        ),
                                  ),
                                ]),

                                countryButtonStyle: CountryButtonStyle(
                                  flagSize: sizer.w(22),
                                  padding: EdgeInsets.only(left: sizer.w(20)),
                                ),
                                style: GoogleFonts.montserrat(
                                  fontSize: sizer.w(14),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.white,
                                  hintText: AppStrings.enterPhoneNum(context),
                                  hintStyle: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w500,
                                    fontSize: sizer.w(15),
                                    color: AppColors.shelterGrey,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 16,
                                  ),
                                  errorStyle: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w500,
                                    fontSize: sizer.w(12),
                                    color: AppColors.redAlert,
                                    height: 1.5,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: AppColors.greyBorder,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: AppColors.white2,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: AppColors.red,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: AppColors.greyBorder,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: sizer.h(8)),
                              AppText(
                                textAlign: TextAlign.start,
                                text: AppStrings.email(context),
                                fontSize: sizer.w(13),
                                fontWeight: FontWeight.w600,
                                color: AppColors.shelterBlack,
                              ),
                              SizedBox(height: sizer.h(5)),
                              AppTextfield(
                                validator: (value) =>
                                    Validator.validateEmail(value, context),
                                keyboardType: TextInputType.emailAddress,
                                controller: signUpController.emailController,
                                hintText: AppStrings.enterEmail(context),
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

                              Obx(
                                () => AppPasswordField(
                                  validator: (value) =>
                                      Validator.validatePassword(
                                        value,
                                        context,
                                      ),
                                  label: AppStrings.password(context),
                                  hintText: AppStrings.enterPassword(context),
                                  controller:
                                      signUpController.passwordController,
                                  isVisible:
                                      signUpController.obscurePassword.value,
                                  onToggleVisibility:
                                      signUpController.togglePasswordVisibility,
                                  appSizer: sizer,
                                ),
                              ),
                              SizedBox(height: sizer.h(12)),
                              Row(
                                children: [
                                  Obx(
                                    () => Theme(
                                      data: Theme.of(context).copyWith(
                                        checkboxTheme: CheckboxThemeData(
                                          side: BorderSide(
                                            color: AppColors.white2,
                                            width: sizer.w(2),
                                          ),
                                        ),
                                      ),
                                      child: Checkbox(
                                        activeColor: AppColors.goldenAmber,
                                        checkColor: AppColors.white,
                                        value: signUpController.checkBox.value,
                                        onChanged: (value) {
                                          signUpController.checkBox.value =
                                              value!;
                                        },
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            sizer.h(4),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  AppText(
                                    text: AppStrings.agreeWith(context),
                                    fontWeight: FontWeight.w500,
                                    fontSize: sizer.w(12),
                                    color: AppColors.grey1,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      context.push(
                                        AppConstants.termsAndConditionsRoute,
                                      );
                                    },
                                    child: AppText(
                                      text: AppStrings.termsAndConditions(
                                        context,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      fontSize: sizer.w(12),
                                      color: AppColors.shelterBlack,
                                      textDecoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: sizer.h(42)),
                              AppButton(
                                height: sizer.h(44),
                                text: AppStrings.createAccount(context),
                                color: AppColors.goldenAmber,
                                textColor: AppColors.white,
                                borderRadius: sizer.w(8),
                                onPressed: () {
                                  if (signUpController.formKey.currentState!
                                      .validate()) {
                                    if (signUpController.checkBox.value ==
                                        true) {
                                      context.push(
                                        AppConstants.verifyOtpRoute,
                                        extra: {
                                          'number':
                                              "+${signUpController.phoneController.value.countryCode}-${signUpController.phoneController.value.nsn}",
                                          'origin': "SignUp",
                                        },
                                      );
                                    } else {
                                      Fluttertoast.showToast(
                                        msg:
                                            AppStrings.pleaseAcceptTheTermsAndConditions(
                                              context,
                                            ),
                                      );
                                    }
                                  }

                                  // context.push(
                                  //   AppConstants.verifyOtpRoute,
                                  //   extra: {
                                  //     'number':
                                  //         "+${signUpController.phoneController.value.countryCode}-${signUpController.phoneController.value.nsn}",
                                  //     'origin': "SignUp",
                                  //   },
                                  // );
                                },
                              ),
                              SizedBox(height: sizer.h(12)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppText(
                                    text: AppStrings.haveAnAccount(context),
                                    fontWeight: FontWeight.w500,
                                    fontSize: sizer.w(14),
                                    color: AppColors.grey1,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      context.go(AppConstants.loginRoute);
                                    },
                                    child: AppText(
                                      text: AppStrings.login(context),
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
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
