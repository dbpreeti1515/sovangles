import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

import '../../../data/services/chat_service.dart';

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
          // Check location permission
          final hasLocationPermission = await _checkLocationPermission();
          if (hasLocationPermission) {
            final user = await prefs.getUserId();
            // final chatService = ChatService();
            // if (user != null) {
            //   chatService.initializeSocket(user);
            // }
            // await chatService.waitUntilConnected();
            final chatService = ChatService.instance;
            if (user != null) {
              chatService.initializeSocket(user);
            }
            await chatService.waitUntilConnected();
            context.go(AppConstants.bottomBarRoute);
          } else {
            context.go(AppConstants.locationAccesRoute);
          }
        } else {
          context.go(AppConstants.signupRoute, extra: {'fromSplash': true});
        }
      }
    });
  }

  Future<bool> _checkLocationPermission() async {
    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      // Check current permission status
      var permission = await Geolocator.checkPermission();

      // If permission is granted or whileInUse, return true
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return true;
      }

      // If permission is denied or deniedForever, return false
      return false;
    } catch (e) {
      debugPrint('Error checking location permission: $e');
      return false;
    }
  }
}
