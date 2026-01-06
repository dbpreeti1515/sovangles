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

  /// Requests location permission and handles navigation
  Future<void> requestLocationPermission(BuildContext context) async {
    try {
      isLoading.value = true;

      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          Fluttertoast.showToast(
            msg: AppStrings.pleaseEnableLocationServicesToContinue(context),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        isLoading.value = false;
        return;
      }

      // Request location permission
      final status = await Permission.location.request();

      if (status.isGranted) {
        // Permission granted, navigate to home screen
        if (context.mounted) {
          context.go(AppConstants.bottomBarRoute);
        }
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, open settings
        if (context.mounted) {
          Fluttertoast.showToast(
            msg: AppStrings.pleaseEnableLocationPermissionFromSettings(context),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        await openAppSettings();
      } else {
        // Permission denied (not permanently)
        if (context.mounted) {
          Fluttertoast.showToast(
            msg: AppStrings.locationPermissionRequired(context),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      if (context.mounted) {
        Fluttertoast.showToast(
          msg: AppStrings.failedToRequestLocationPermission(context),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
