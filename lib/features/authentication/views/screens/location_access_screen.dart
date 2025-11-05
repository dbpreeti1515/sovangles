import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class LocationAccessScreen extends StatelessWidget {
  const LocationAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: appSizer.w(20)),
          child: Column(
            children: [
              SizedBox(height: appSizer.h(40.72)),
              Image.asset(AppImagesPng.logo, width: appSizer.w(159)),
              SizedBox(height: appSizer.h(41)),
              Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  text: 'Give Sovangels access to your\nprecise location',
                  fontSize: appSizer.w(18),
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: appSizer.h(12)),
              AppText(
                text:
                    'Sovangels needs your precise location to give you turn-by-turn directions and other useful features.',
                fontSize: appSizer.w(14),
                fontWeight: FontWeight.w300,
                color: AppColors.white,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: appSizer.w(20),
            vertical: appSizer.h(30),
          ),
          child: AppButton(
            borderRadius: appSizer.w(10),
            color: AppColors.goldenAmber2,
            textColor: AppColors.white,
            fontWeight: FontWeight.w700,
            height: appSizer.h(50),
            onPressed: () {
              context.go(AppConstants.bottomBarRoute);
            },
            text: 'Continue',
          ),
        ),
      ),
    );
  }
}
