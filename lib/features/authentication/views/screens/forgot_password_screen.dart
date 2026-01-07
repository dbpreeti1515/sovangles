import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/authentication/controllers/forgot_password_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/textfields/phone_field.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  final ForgotPasswordController controller = Get.put(
    ForgotPasswordController(),
  );
  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.clearControllers();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white1,
        appBar: SimpleAppBar(
          title: '',
          leadingTap: () {
            controller.clearControllers();
            context.pop();
          },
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
                    key: controller.formKey,
                    child: PhoneInputField(
                      controller: controller.phoneController,
                      hintText: AppStrings.enterPhoneNum(context),
                    ),
                  ),
                  // SizedBox(height: appSizer.h(394)),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(25),
            vertical: appSizer.h(25),
          ),
          child: SafeArea(
            child: AppButton(
              borderRadius: appSizer.w(10),
              color: AppColors.goldenAmber2,
              textColor: AppColors.white,
              fontWeight: FontWeight.w700,
              height: appSizer.h(44),
              onPressed: () {
                if (controller.formKey.currentState!.validate()) {
                  controller.forgotPassword(context);
                  // context.push(
                  //   AppConstants.verifyOtpRoute,
                  //   extra: {
                  //     'number':
                  //         "+${authController.phoneController.value.countryCode}-${authController.phoneController.value.nsn}",
                  //     'origin': "ForgotPassword",
                  //   },
                  // );
                }
              },
              text: AppStrings.sendOtp(context),
            ),
          ),
        ),
      ),
    );
  }
}
