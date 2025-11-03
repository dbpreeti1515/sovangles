import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/authentication/controllers/otp_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key, required this.nextRoute});

  final String nextRoute;

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);

    // Register controller (one instance only)
    final OtpController controller = Get.put(OtpController());

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar:
          // SimpleAppBar(title: AppStrings.verify),
          AppBar(
            backgroundColor: AppColors.white1,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Padding(
                padding: EdgeInsets.only(left: sizer.w(20), right: sizer.w(12)),
                child: SvgPicture.asset(AppSvgs.arrowLeft),
              ),
            ),
            centerTitle: true,
            title: AppText(
              text: AppStrings.verify,
              fontSize: sizer.w(17),
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),

      /// ✅ Use SafeArea + Column with Expanded to prevent layout conflict
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(20),
            vertical: sizer.h(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ---- Top Section ----
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      AppText(
                        text: AppStrings.letsVerifyPhNum,
                        fontWeight: FontWeight.w700,
                        fontSize: sizer.w(20),
                        color: AppColors.primary,
                      ),
                      SizedBox(height: sizer.h(5)),
                      AppText(
                        text: AppStrings.verifyDesc,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey1,
                      ),
                      SizedBox(height: sizer.h(25)),

                      /// ---- OTP Boxes ----
                      GetBuilder<OtpController>(
                        builder: (_) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(4, (index) {
                              return SizedBox(
                                height: sizer.h(62),
                                width: sizer.w(62),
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
                                    fontSize: sizer.w(24),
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
                                        color: AppColors.black,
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
                    borderRadius: 8,
                    borderColor: AppColors.goldenAmber2,
                    color: AppColors.goldenAmber2,
                    textColor: AppColors.white,
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w700,
                    height: sizer.h(44),
                    onPressed: () {
                      // Example: Navigate to next route
                      context.push(nextRoute);
                    },
                    text: AppStrings.verifyOTP,
                  ),
                  SizedBox(height: sizer.h(12)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: AppStrings.iDidntReceive,
                        fontWeight: FontWeight.w400,
                        fontSize: sizer.w(14),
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
                          fontSize: sizer.w(14),
                          color: AppColors.goldenAmber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
