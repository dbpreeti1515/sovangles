import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/mobile_status_bar.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/authentication/controllers/location_access_controller.dart';

class LocationAccessScreen extends StatelessWidget {
  const LocationAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final controller = Get.put(LocationAccessController());
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: MobileStatusBar.darkBackgroundStyle,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(20),
            vertical: appSizer.h(20),
          ),
          child: Column(
            children: [
              SizedBox(height: appSizer.h(40.72)),
              Image.asset(AppImagesPng.logo, width: appSizer.w(159)),
              SizedBox(height: appSizer.h(41)),
              Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  text: AppStrings.giveSovangelsAccessToYourPreciseLocation(
                    context,
                  ),
                  fontSize: appSizer.w(18),
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: appSizer.h(12)),
              AppText(
                text:
                    AppStrings.sovangelsNeedsYourPreciseLocationToGiveYouTurnByTurnDirectionsAndOtherUsefulFeatures(
                      context,
                    ),
                fontSize: appSizer.w(14),
                fontWeight: FontWeight.w300,
                color: AppColors.white,
                maxLines: 5,
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: appSizer.w(20),
              vertical: appSizer.h(30),
            ),
            child: Obx(
              () => AppButton(
                borderRadius: appSizer.w(10),
                color: AppColors.goldenAmber2,
                textColor: AppColors.white,
                fontWeight: FontWeight.w700,
                height: appSizer.h(50),
                onPressed: controller.isLoading.value
                    ? null
                    : () {
                        controller.requestLocationPermission(context);
                      },
                text: AppStrings.continueText(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
