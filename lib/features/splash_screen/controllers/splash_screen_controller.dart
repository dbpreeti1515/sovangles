import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class SplashScreenController extends GetxController {
  void startSplashTimer(BuildContext context) {
    Timer(Duration(milliseconds: 3980), () {
      context.go(AppConstants.signupRoute);
    });
  }
}
