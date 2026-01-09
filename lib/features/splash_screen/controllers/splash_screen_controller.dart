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
  final UserPreferences _prefs;
  final ChatService _chatService;

  SplashScreenController({UserPreferences? prefs, ChatService? chatService})
    : _prefs = prefs ?? UserPreferences(),
      _chatService = chatService ?? ChatService.instance;

  @visibleForTesting
  Future<void> precacheLogo(BuildContext context) async {
    await precacheImage(AssetImage(AppImagesPng.logo), context);
  }

  @visibleForTesting
  void goRoute(BuildContext context, String route, {Object? extra}) {
    context.go(route, extra: extra);
  }

  @visibleForTesting
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @visibleForTesting
  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  void startSplashTimer(BuildContext context, {Duration? duration}) {
    Timer(duration ?? Duration(milliseconds: 1450), () async {

      await precacheImage(AssetImage(AppImagesPng.logo), context);
      if (context.mounted) {
        final isLoggedIn = await _prefs.getIsLoggedIn();
        if (isLoggedIn) {
          final hasLocationPermission = await _checkLocationPermission();
          if (hasLocationPermission) {
            final user = await _prefs.getUserId();
            if (user != null) {
              _chatService.initializeSocket(user);
            }

            // Wait for socket connection with timeout - don't block app if offline
            try {
              await chatService.waitUntilConnected(timeout: Duration(seconds: 3));
            } catch (e) {
              debugPrint('Socket connection failed or timed out: $e');
              // Continue anyway - socket will connect when internet is available
            }
            context.go(AppConstants.bottomBarRoute);
          } else {
            goRoute(context, AppConstants.locationAccesRoute);
          }
        } else {
          goRoute(
            context,
            AppConstants.signupRoute,
            extra: {'fromSplash': true},
          );
        }
      }
    });
  }

  Future<bool> _checkLocationPermission() async {
    try {
      // Check if location services are enabled
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      // Check current permission status
      var permission = await checkPermission();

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
