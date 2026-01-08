import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class LocationAccessController extends GetxController {
  final RxBool isLoading = false.obs;

  @visibleForTesting
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @visibleForTesting
  Future<PermissionStatus> requestPermission() {
    return Permission.location.request();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  @visibleForTesting
  void goRoute(BuildContext context, String route) {
    context.go(route);
  }

  @visibleForTesting
  Future<bool> openSettings() {
    return openAppSettings();
  }

  /// Requests location permission and handles navigation
  Future<void> requestLocationPermission(BuildContext context) async {
    try {
      isLoading.value = true;

      // Check if location services are enabled
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          showToast(AppStrings.pleaseEnableLocationServicesToContinue(context));
        }
        isLoading.value = false;
        return;
      }

      // Request location permission
      final status = await requestPermission();

      if (status.isGranted) {
        // Permission granted, navigate to home screen
        if (context.mounted) {
          goRoute(context, AppConstants.bottomBarRoute);
        }
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, open settings
        if (context.mounted) {
          showToast(
            AppStrings.pleaseEnableLocationPermissionFromSettings(context),
          );
        }
        await openSettings();
      } else {
        // Permission denied (not permanently)
        if (context.mounted) {
          showToast(AppStrings.locationPermissionRequired(context));
        }
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      if (context.mounted) {
        showToast(AppStrings.failedToRequestLocationPermission(context));
      }
    } finally {
      isLoading.value = false;
    }
  }
}
