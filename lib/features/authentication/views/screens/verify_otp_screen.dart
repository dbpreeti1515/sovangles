import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:sovangels/features/authentication/controllers/verify_otp_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/validators/validators.dart';

class VerifyOtpScreen extends StatelessWidget {
  final String number;
  final String origin;

  const VerifyOtpScreen({
    super.key,
    required this.number,
    required this.origin,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    final VerifyOtpController controller = Get.put(VerifyOtpController());
    final formKey = GlobalKey<FormState>();

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.otpController.clear();
        }
      },
      child: Form(
        key: formKey,
        child: Scaffold(
          backgroundColor: AppColors.white1,
          appBar: SimpleAppBar(
            title: AppStrings.verify(context),
            showBackButton: true,
            leadingTap: () {
              context.pop();
              controller.otpController.clear();
            },
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(20),
                vertical: sizer.h(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  origin == "SignUp"
                      ? AppText(
                          text: AppStrings.letsVerifyPhNum(context),
                          fontWeight: FontWeight.w700,
                          fontSize: sizer.w(20),
                          color: AppColors.primary,
                        )
                      : AppText(
                          text: AppStrings.otpVerification(context),
                          fontWeight: FontWeight.w700,
                          fontSize: sizer.w(20),
                          color: AppColors.primary,
                        ),
                  SizedBox(height: sizer.h(5)),
                  AppText(
                    text:
                        AppStrings.verifyDesc1(context) +
                        number +
                        AppStrings.verifyDesc2(context),
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey1,
                  ),
                  SizedBox(height: sizer.h(25)),

                  /// ---- OTP Boxes ----
                  Center(
                    child: Pinput(
                      errorPinTheme: PinTheme(
                        width: sizer.w(62),
                        height: sizer.h(64),
                        decoration: BoxDecoration(
                          color: AppColors.grey2,
                          borderRadius: BorderRadius.circular(sizer.w(8)),
                          border: Border.all(color: AppColors.redAlert),
                        ),
                      ),
                      errorTextStyle: TextStyle(
                        fontSize: sizer.w(12),
                        fontWeight: FontWeight.w400,
                        color: AppColors.redAlert,
                      ),
                      controller: controller.otpController,
                      length: 4,
                      defaultPinTheme: PinTheme(
                        width: sizer.w(62),
                        height: sizer.h(64),
                        textStyle: TextStyle(
                          fontSize: sizer.w(24),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey2,
                          borderRadius: BorderRadius.circular(sizer.w(8)),
                        ),
                      ),
                      submittedPinTheme: PinTheme(
                        width: sizer.w(62),
                        height: sizer.h(64),
                        textStyle: TextStyle(
                          fontSize: sizer.w(24),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey2,
                          borderRadius: BorderRadius.circular(sizer.w(8)),
                          border: Border.all(color: AppColors.black),
                        ),
                      ),
                      separatorBuilder: (index) => SizedBox(width: sizer.w(28)),
                      validator: (value) =>
                          Validator.validateOtp(value, context),
                    ),
                  ),

                  SizedBox(height: sizer.h(30)),

                  Obx(
                    () => Align(
                      alignment: Alignment.center,
                      child: AppText(
                        text: controller.countdown.value > 0
                            ? "${AppStrings.youCanResendTheCodeIn(context)} ${controller.countdown.value} ${AppStrings.seconds(context)}"
                            : '',
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(20),
                vertical: sizer.h(25),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    borderRadius: 8,
                    borderColor: AppColors.goldenAmber2,
                    color: AppColors.goldenAmber2,
                    textColor: AppColors.white,
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w700,
                    height: sizer.h(44),
                    onPressed: origin == "SignUp"
                        ? () {
                            // Sign Up Flow Navigation
                            if (formKey.currentState!.validate()) {
                              controller.verifyOtp(
                                context,
                                phoneNumber: number,
                              );
                            }
                          }
                        : () {
                            // Forgot Password Flow Navigation
                            if (formKey.currentState!.validate()) {
                              controller.verifyForgotPasswordOtp(
                                context,
                                phoneNumber: number,
                              );
                            }
                          },
                    text: AppStrings.verifyOTP(context),
                  ),
                  SizedBox(height: sizer.h(12)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: AppStrings.iDidntReceive(context),
                        fontWeight: FontWeight.w400,
                        fontSize: sizer.w(14),
                        color: AppColors.grey1,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          // handle resend logic
                          // Controller will show toast if timer is still active
                          controller.resendOtp(context, phoneNumber: number);
                        },
                        child: AppText(
                          text: AppStrings.resend(context),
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
        ),
      ),
    );
  }
}
