import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/splash_screen/controllers/splash_screen_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/helper/mobile_status_bar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenViewState();
}

class _SplashScreenViewState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    final controller = Get.put(SplashScreenController());
    controller.startSplashTimer(context);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: MobileStatusBar.darkBackgroundStyle,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Lottie.asset(AppJsonImage.splash, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
