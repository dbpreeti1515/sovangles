import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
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

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;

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

        context?.pop();

        if (snackbarContext != null) {
          Future.delayed(const Duration(milliseconds: 200), () {
            emergencySnackBar(context: context!, title: alertTitle);
          });
        }
        await shareCurrentLocationToWhatsApp();
        // Fluttertoast.showToast(msg: response['message'] ?? '');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: AppStrings.somethingWentWrong(context!));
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
        isSnackBarActive.value = false;
        context?.pop();
        context?.pop();
      }
    } catch (e) {
      Fluttertoast.showToast(msg: AppStrings.somethingWentWrong(context!));
    } finally {
      isLoading.value = false;
    }
  }
}
