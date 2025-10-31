import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/authentication/controllers/otp_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key, required this.nextRoute});

  final String nextRoute;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    // Register controller (one instance only)
    final OtpController controller = Get.put(OtpController());

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar:
          // SimpleAppBar(title: AppStrings.verify),
          AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: SvgPicture.asset(AppSvgs.arrowLeft),
                ),
                AppText(
                  text: AppStrings.verify,
                  fontSize: w * 0.045,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 24),
              ],
            ),
          ),

      /// ✅ Use SafeArea + Column with Expanded to prevent layout conflict
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.06),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ---- Top Section ----
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: h * 0.02),
                      AppText(
                        text: AppStrings.letsVerifyPhNum,
                        fontWeight: FontWeight.w700,
                        fontSize: w * 0.05,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: h * 0.008),
                      AppText(
                        text: AppStrings.verifyDesc,
                        fontSize: w * 0.036,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey1,
                      ),
                      SizedBox(height: h * 0.05),

                      /// ---- OTP Boxes ----
                      GetBuilder<OtpController>(
                        builder: (_) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(4, (index) {
                              return SizedBox(
                                height: h * 0.075,
                                width: w * 0.15,
                                child: TextFormField(
                                  controller: controller.controllers[index],
                                  focusNode: controller.focusNodes[index],
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(1),
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: TextStyle(
                                    fontSize: w * 0.05,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.grey2,
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.goldenAmber2,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onChanged: (value) =>
                                      controller.onChanged(value, index),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              /// ---- Bottom Section ----
              Column(
                children: [
                  AppButton(
                    borderRadius: 10,
                    borderColor: AppColors.goldenAmber2,
                    color: AppColors.goldenAmber2,
                    textColor: AppColors.white,
                    fontSize: w * 0.036,
                    fontWeight: FontWeight.w700,
                    height: h * 0.06,
                    width: w,
                    onPressed: () {
                      // Example: Navigate to next route
                      context.push(nextRoute);
                    },
                    text: AppStrings.verifyOTP,
                  ),
                  SizedBox(height: h * 0.015),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: AppStrings.iDidntReceive,
                        fontWeight: FontWeight.w400,
                        fontSize: w * 0.0348,
                        color: AppColors.grey1,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          // handle resend logic
                        },
                        child: AppText(
                          text: AppStrings.resend,
                          fontWeight: FontWeight.w500,
                          fontSize: w * 0.0348,
                          color: AppColors.goldenAmber,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: h * 0.03),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
