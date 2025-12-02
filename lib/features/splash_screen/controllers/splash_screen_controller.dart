import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class SplashScreenController extends GetxController {
  void startSplashTimer(BuildContext context, {Duration? duration}) {
    Timer(duration ?? Duration(milliseconds: 2300), () async {
      await precacheImage(AssetImage(AppImagesPng.logo), context);
      // Future.microtask(() {
      //   context.go(AppConstants.signupRoute, extra: {'fromSplash': true});
      // });
      if (context.mounted) {
        final prefs = UserPreferences();
        final isLoggedIn = await prefs.getIsLoggedIn();
        if (isLoggedIn) {
          context.go(AppConstants.bottomBarRoute);
        } else {
          context.go(AppConstants.signupRoute, extra: {'fromSplash': true});
        }
      }
    });
  }
}
