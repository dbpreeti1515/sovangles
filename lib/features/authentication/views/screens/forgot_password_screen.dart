import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/authentication/controllers/auth_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  final AuthController authController = Get.put(AuthController());
  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(title: ''),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: appSizer.w(25)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: appSizer.h(20)),
                AppText(
                  text: AppStrings.forgotPassword(context),
                  fontWeight: FontWeight.w700,
                  fontSize: appSizer.w(20),
                  color: AppColors.primary,
                ),
                SizedBox(height: appSizer.h(5)),
                AppText(
                  text: AppStrings.forgotDesc(context),
                  fontSize: appSizer.w(14),
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey1,
                ),
                SizedBox(height: appSizer.h(25)),
                AppText(
                  text: AppStrings.enterRegisteredPhoneNumber(context),
                  fontSize: appSizer.w(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.shelterBlack,
                ),
                SizedBox(height: appSizer.h(10)),
                Form(
                  key: authController.formKey,
                  child: PhoneFormField(
                    controller: authController.phoneController,
                    validator: PhoneValidator.compose([
                      PhoneValidator.required(
                        context,
                        errorText: AppStrings.pleaseEnterValidContactNo(
                          context,
                        ),
                      ),
                      PhoneValidator.validMobile(
                        context,
                        errorText: AppStrings.pleaseEnterValidContactNo(
                          context,
                        ),
                      ),
                    ]),
                    countryButtonStyle: CountryButtonStyle(
                      flagSize: appSizer.w(22),
                      padding: EdgeInsets.only(
                        left: appSizer.w(20),
                        // right: sizer.w(12),
                      ),
                    ),
                    style: GoogleFonts.montserrat(
                      fontSize: appSizer.w(14),
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                      hintText: AppStrings.enterPhoneNum(context),
                      hintStyle: TextStyle(
                        fontFamily: GoogleFonts.montserrat().fontFamily,
                        fontWeight: FontWeight.w500,
                        fontSize: appSizer.w(15),
                        color: AppColors.shelterGrey,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.greyBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.white2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.red),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.greyBorder),
                      ),
                    ),
                  ),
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
            borderRadius: appSizer.w(10),
            color: AppColors.goldenAmber2,
            textColor: AppColors.white,
            fontWeight: FontWeight.w700,
            height: appSizer.h(44),
            onPressed: () {
              if (authController.formKey.currentState!.validate()) {
                context.push(
                  AppConstants.verifyOtpRoute,
                  extra: {
                    'number':
                        "+${authController.phoneController.value.countryCode}-${authController.phoneController.value.nsn}",
                    'origin': "ForgotPassword",
                  },
                );
              }
            },
            text: AppStrings.sendOtp(context),
          ),
        ),
      ),
    );
  }
}
