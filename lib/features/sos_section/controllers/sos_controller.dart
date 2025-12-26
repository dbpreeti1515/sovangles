import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sovangels/data/data sources/local/user_prefrence.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/sos_section/views/widgets/emergency_snackbar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class SosController extends GetxController {
  BuildContext? context;
  SosController({this.context});
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;
  final isSnackBarActive = false.obs;
  final isLoading = false.obs;

  final RxInt _emergencyCount = 0.obs;
  final RxInt _nearbyUsersCount = 12.obs;
  final RxInt _emergencyContactsCount = 3.obs;
  final RxInt _emergencyTime = 30.obs;

  final Rx<Position?> _userPosition = Rx<Position?>(null);
  final UserPreferences _userPreferences = UserPreferences();

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;

  @override
  void onInit() {
    super.onInit();
    _loadEmergencySnackBarStatus();
  }

  // Load emergency snackbar status from local storage
  Future<void> _loadEmergencySnackBarStatus() async {
    try {
      final isActive = await _userPreferences.getEmergencySnackBarStatus();
      // Only set the value, but don't show snackbar here (context might not be ready)
      // The snackbar will be restored in restoreEmergencySnackBar() when context is available
      isSnackBarActive.value = isActive;
    } catch (e) {
      log('Error loading emergency snackbar status: $e');
      isSnackBarActive.value = false;
    }
  }

  // Save emergency snackbar status to local storage
  Future<void> saveEmergencySnackBarStatus(bool isActive) async {
    try {
      await _userPreferences.setEmergencySnackBarStatus(isActive);
      isSnackBarActive.value = isActive;
    } catch (e) {
      log('Error saving emergency snackbar status: $e');
    }
  }

  // Restore emergency snackbar if it was active
  Future<void> restoreEmergencySnackBar(BuildContext context) async {
    try {
      final isActive = await _userPreferences.getEmergencySnackBarStatus();
      if (isActive && context.mounted) {
        // Update the context
        this.context = context;
        // Restore the snackbar
        final alertTitle = AppStrings.alertSentSuccessfully(context);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (this.context != null && this.context!.mounted) {
            // Show the snackbar - this will also set isSnackBarActive to true
            emergencySnackBar(context: this.context!, title: alertTitle);
          } else {
            // If context is not available, reset the status
            log(
              'Context not available for restoring snackbar, resetting status',
            );
            isSnackBarActive.value = false;
            _userPreferences.setEmergencySnackBarStatus(false);
          }
        });
      } else {
        // Make sure status is false if not active or context not mounted
        isSnackBarActive.value = false;
        if (!isActive) {
          // Clear any stale status
          await _userPreferences.setEmergencySnackBarStatus(false);
        }
      }
    } catch (e) {
      log('Error restoring emergency snackbar: $e');
      // On error, set to false to be safe
      isSnackBarActive.value = false;
      await _userPreferences.setEmergencySnackBarStatus(false);
    }
  }

  Future<bool> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(
        msg: AppStrings.pleaseEnableLocationServicesToContinue(context!),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      Fluttertoast.showToast(
        msg: AppStrings.locationPermissionRequired(context!),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      Fluttertoast.showToast(
        msg: AppStrings.pleaseEnableLocationPermissionFromSettings(context!),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    return true;
  }

  Future<Position?> _getCurrentLocation() async {
    final hasPermission = await requestLocationPermission();
    if (!hasPermission) return null;

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    _userPosition.value = position;
    return position;
  }

  Future<void> shareCurrentLocationToWhatsApp() async {
    try {
      isLoading.value = true;

      final location = await _getCurrentLocation();
      if (location == null) {
        Fluttertoast.showToast(
          msg: AppStrings.unableToFetchCurrentLocation(context!),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      final mapsUrl =
          'https://sovangels.com//map_screen?/q=${location.latitude},${location.longitude}';

      final message = '${AppStrings.myCurrentLocation(context!)}: $mapsUrl';
      await Share.share(
        message,
        subject: AppStrings.myCurrentLocation(context!),
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: AppStrings.somethingWentWrong(context!),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Send Emergency Alert -----------------
  Future<void> sendEmergencyAlert() async {
    try {
      isLoading.value = true;
      final response = await HomeRepo().sendEmergencyAlert();
      if (response['status'] == true) {
        log('response: ${response['message']}');
        final snackbarContext = GoRouter.of(
          context!,
        ).routerDelegate.navigatorKey.currentContext;
        final alertTitle = AppStrings.alertSentSuccessfully(context!);

        // Safely pop the context
        try {
          if (context != null) {
            context!.pop();
          } else {
            Get.back();
          }
        } catch (e) {
          // If context is deactivated, use Get.back() as fallback
          try {
            Get.back();
          } catch (_) {
            log('Could not navigate back: $e');
          }
        }

        if (snackbarContext != null) {
          Future.delayed(const Duration(milliseconds: 200), () {
            try {
              if (context != null) {
                emergencySnackBar(context: context!, title: alertTitle);
              }
            } catch (e) {
              log('Could not show snackbar: $e');
            }
          });
        }
        await shareCurrentLocationToWhatsApp();
        // Fluttertoast.showToast(msg: response['message'] ?? '');
      }
    } catch (e, stackTrace) {
      log('error: $e');
      log('stackTrace: $stackTrace');
      Fluttertoast.showToast(
        msg: e.toString().replaceAll("Error during communication", ''),
      );
      // Safely pop the context to avoid deactivated widget error
      try {
        if (context != null) {
          context!.pop();
        } else {
          Get.back();
        }
      } catch (navigationError) {
        // If navigation fails, try Get.back() as fallback
        try {
          Get.back();
        } catch (_) {
          // If both fail, just log the error
          log('Could not navigate back: $navigationError');
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Cancel Emergency Alert -----------------
  Future<void> cancelEmergencyAlert() async {
    try {
      isLoading.value = true;
      final response = await HomeRepo().cancelEmergencyAlert();
      if (response['status'] == true) {
        log('response: ${response['message']}');
        Fluttertoast.showToast(msg: response['message'] ?? '');
        ScaffoldMessenger.of(context!).hideCurrentSnackBar();
        await saveEmergencySnackBarStatus(false);
        context?.pop();
        context?.pop();
      }
    } catch (e, stackTrace) {
      log('error: $e');
      log('stackTrace: $stackTrace');
      context?.pop();
    } finally {
      isLoading.value = false;
    }
  }
}
