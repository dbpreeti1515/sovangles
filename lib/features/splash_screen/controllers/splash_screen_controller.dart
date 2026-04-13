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
    Timer(duration ?? Duration(milliseconds: 1450), () async {
      await precacheImage(AssetImage(AppImagesPng.logo), context);
      if (context.mounted) {
        final prefs = UserPreferences();
        final isLoggedIn = await prefs.getIsLoggedIn();
        if (isLoggedIn) {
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
            // Wait for socket connection with timeout - don't block app if offline
            try {
              await chatService.waitUntilConnected(
                timeout: Duration(seconds: 3),
              );
            } catch (e) {
              debugPrint('Socket connection failed or timed out: $e');
              // Continue anyway - socket will connect when internet is available
            }
            if (context.mounted) {
              context.go(AppConstants.bottomBarRoute);
            }
          } else {
            if (context.mounted) {
              context.go(AppConstants.locationAccesRoute);
            }
          }
        } else {
          if (context.mounted) {
            context.go(AppConstants.signupRoute, extra: {'fromSplash': true});
          }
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
