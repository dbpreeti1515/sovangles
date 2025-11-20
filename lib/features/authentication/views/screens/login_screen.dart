import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/authentication/controllers/login_screen_controller.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/textfields/app_password_field.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/helper/mobile_status_bar.dart';
import 'package:sovangels/utils/validators/validators.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/routes/app_constants.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/components/buttons/app_button.dart';
import '../../../../utils/components/text/app_text.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginScreenController loginScreenController = Get.put(
    LoginScreenController(),
  );

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: MobileStatusBar.darkBackgroundStyle,
      child: Scaffold(
        backgroundColor: AppColors.primary,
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
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        key: loginScreenController.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: AppStrings.phoneNum(context),
                              fontSize: sizer.w(13),
                              fontWeight: FontWeight.w600,
                              color: AppColors.shelterBlack,
                            ),
                            SizedBox(height: 5),
                            // AppTextfield(
                            //   validator: (value) =>
                            //       Validator.validateContactNo(value, context),
                            //   keyboardType: TextInputType.phone,
                            //   controller: loginScreenController.phoneController,
                            //   maxLines: 1,
                            //   hintText: AppStrings.enterPhoneNum(context),
                            //   prefixIcon: Padding(
                            //     padding: EdgeInsets.only(
                            //       top: sizer.h(16),
                            //       bottom: sizer.h(16),
                            //       left: sizer.w(20),
                            //       right: sizer.w(12),
                            //     ),
                            //     child: SvgPicture.asset(
                            //       AppSvgs.callIcon,
                            //       width: sizer.w(20),
                            //     ),
                            //   ),
                            // ),
                            PhoneFormField(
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
                                padding: EdgeInsets.only(
                                  left: sizer.w(20),
                                  // right: sizer.w(12),
                                ),
                              ),
                              initialValue: PhoneNumber.parse('+34'),
                              style: TextStyle(
                                fontFamily: GoogleFonts.montserrat().fontFamily,
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.white,
                                hintText: AppStrings.enterPhoneNum(context),
                                hintStyle: TextStyle(
                                  fontFamily:
                                      GoogleFonts.montserrat().fontFamily,
                                  fontWeight: FontWeight.w500,
                                  fontSize: sizer.w(15),
                                  color: AppColors.shelterGrey,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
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
                                  borderSide: BorderSide(color: AppColors.red),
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

                            Obx(
                              () => AppPasswordField(
                                validator: (value) =>
                                    Validator.validatePassword(value, context),
                                label: AppStrings.password(context),
                                hintText: AppStrings.enterPassword(context),
                                controller:
                                    loginScreenController.passwordController,
                                isVisible:
                                    loginScreenController.obscurePassword.value,
                                onToggleVisibility: loginScreenController
                                    .togglePasswordVisibility,
                                appSizer: sizer,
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
                                    text: AppStrings.forgotPassword(context),
                                    fontSize: sizer.w(14),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: sizer.h(236)),
                            AppButton(
                              text: AppStrings.login(context),
                              borderRadius: sizer.w(8),
                              color: AppColors.goldenAmber2,
                              textColor: AppColors.white,
                              fontWeight: FontWeight.w700,
                              height: sizer.h(44),
                              onPressed: () {
                                // if (loginScreenController.formKey.currentState!
                                //     .validate()) {
                                //   context.push(AppConstants.locationAccesRoute);
                                // }
                                context.push(AppConstants.locationAccesRoute);
                                AppSnackBar.showSnackbar(
                                  context: context,
                                  message: AppStrings.loginSuccessful(context),
                                );
                              },
                            ),
                            SizedBox(height: sizer.h(12)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppText(
                                  text: AppStrings.dontHaveAnAccount(context),
                                  fontWeight: FontWeight.w500,
                                  fontSize: sizer.w(14),
                                  color: AppColors.grey1,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.go(AppConstants.signupRoute);
                                  },
                                  child: AppText(
                                    text: AppStrings.signup(context),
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
    );
  }
}
