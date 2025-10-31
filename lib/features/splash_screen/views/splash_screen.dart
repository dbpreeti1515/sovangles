// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:lottie/lottie.dart';
// import 'package:sovangels/features/splash_screen/controllers/splash_screen_controller.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenViewState();
// }

// class _SplashScreenViewState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     final controller = Get.put(SplashScreenController());
//     controller.startSplashTimer(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     // final width = MediaQuery.sizeOf(context).width;
//     //-----------this line for an appbar colour----------------
//     SystemChrome.setSystemUIOverlayStyle(
//       SystemUiOverlayStyle(
//         // statusBarColor: AppColors.splashBg,
//         statusBarIconBrightness: Brightness.dark,
//         statusBarBrightness: Brightness.light,
//       ),
//     );

//     return Scaffold(
//       // backgroundColor: AppColors.splashBg,
//       body: Center(
//         child: ClipRect(
//           child: Align(
//             alignment: Alignment.center,
//             heightFactor: 0.9,
//             widthFactor: 1.0,
//             child: Lottie.asset("assets/json/splash.json", fit: BoxFit.cover),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/splash_screen/controllers/splash_screen_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';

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
    // final width = MediaQuery.sizeOf(context).width;
    //-----------this line for an appbar colour----------------
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Lottie.asset("assets/json/splash.json", fit: BoxFit.cover),
      ),
    );
  }
}
