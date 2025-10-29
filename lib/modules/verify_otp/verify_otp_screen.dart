import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_button.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'otp_controller.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key, required this.nextRoute});

  final String nextRoute;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: SvgPicture.asset(AppSvgs.arrow_left),
            ),
            AppText(
              text: AppStrings.verify,
              fontSize: w * 0.0398,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
            const SizedBox(width: 24),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * 0.04975),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                AppText(
                  text: AppStrings.letsVerifyPhNum,
                  fontWeight: FontWeight.w700,
                  fontSize: w * 0.0497,
                  color: AppColors.primary,
                ),
                SizedBox(height: h * 0.00572),
                AppText(
                  text: AppStrings.verifyDesc,
                  fontSize: w * 0.0348,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey1,
                ),
                SizedBox(height: h * 0.03432),
                GetBuilder<OtpController>(
                  builder: (controller) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (index) {
                        return SizedBox(
                          height: h * 0.0732,
                          width: w * 0.1542,
                          child: TextFormField(
                            controller: controller.controllers[index],
                            focusNode: controller.focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(1),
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
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: AppColors.black),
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
            Column(
              children: [
                AppButton(
                  borderRadius: 10,
                  borderColor: AppColors.goldenAmber2,
                  color: AppColors.goldenAmber2,
                  textColor: AppColors.white,
                  fontSize: w * 0.0348,
                  fontWeight: FontWeight.w700,
                  height: h * 0.0572,
                  width: w,
                  onPressed: () {
                    context.push(AppConstants.residenceRoutes);
                  },
                  text: AppStrings.verifyOTP,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      text: AppStrings.iDidntReceive,
                      fontWeight: FontWeight.w400,
                      fontSize: w * 0.0348,
                      color: AppColors.grey1,
                    ),
                    AppText(
                      text: AppStrings.resend,
                      fontWeight: FontWeight.w400,
                      fontSize: w * 0.0348,
                      color: AppColors.goldenAmber,
                    ),
                  ],
                ),
                SizedBox(height: h * 0.04),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
