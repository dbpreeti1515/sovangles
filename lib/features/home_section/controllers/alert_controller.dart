import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/models/nearby_alerts_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

import '../../../utils/constants/enums.dart';

class AlertController extends GetxController {
  // ------------------- Repository -------------------
  late final HomeRepo homeRepo;

  AlertController({HomeRepo? homeRepo}) {
    this.homeRepo = homeRepo ?? HomeRepo();
  }

  // ------------------- Helper Methods -------------------
  @visibleForTesting
  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @visibleForTesting
  double getDistanceBetween(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  // ------------------- Observable States -------------------
  final RxList<NearbyAlertUser> nearbyAlerts = <NearbyAlertUser>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Track which alert buttons have been tapped by alert index
  final RxMap<int, bool> buttonTappedStates = <int, bool>{}.obs;

  // User's current location for distance calculation
  Position? currentUserPosition;

  @override
  void onInit() {
    super.onInit();
    fetchNearbyAlerts();
  }

  void updateChatRequestStatus({
    required int index,
    required ChatRequestStatus status,
  }) {
    final updatedUser = nearbyAlerts[index].copyWith(chatRequestStatus: status);

    nearbyAlerts[index] = updatedUser; // 🔥 THIS triggers UI rebuild
  }

  // ------------------- API Call -------------------
  Future<void> fetchNearbyAlerts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await homeRepo.nearbyAlerts();
      final model = NearbyAlertsModel.fromJson(response);

      if (model.status && model.data.isNotEmpty) {
        nearbyAlerts.value = model.data;
        log("Nearby alerts fetched: ${nearbyAlerts.length}");
      } else {
        nearbyAlerts.clear();
        log("No nearby alerts found");
      }
    } catch (e) {
      log('Error fetching nearby alerts: $e');
      errorMessage.value = e.toString();
      nearbyAlerts.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // Get current user location for distance calculation
  Future<void> getCurrentUserLocation() async {
    try {
      currentUserPosition = await getCurrentPosition();
    } catch (e) {
      log('Error getting current location: $e');
    }
  }

  // Calculate distance between user and alert location
  String calculateDistance(NearbyAlertUser alert) {
    if (currentUserPosition == null ||
        (alert.location?.coordinates.length ?? 0) < 2) {
      return '';
    }

    try {
      final alertLat = alert.location?.coordinates[1];
      final alertLng = alert.location?.coordinates[0];

      final distanceInMeters = getDistanceBetween(
        currentUserPosition!.latitude,
        currentUserPosition!.longitude,
        alertLat ?? 0.0,
        alertLng ?? 0.0,
      );

      if (distanceInMeters < 1000) {
        return '${distanceInMeters.toStringAsFixed(0)} m away';
      } else {
        final distanceInKm = distanceInMeters / 1000;
        return '${distanceInKm.toStringAsFixed(1)} km away';
      }
    } catch (e) {
      log('Error calculating distance: $e');
      return '';
    }
  }

  // Get button state for a specific alert
  bool isButtonTapped(int alertIndex) {
    return buttonTappedStates[alertIndex] ?? false;
  }

  // Toggle button state for a specific alert
  void toggleButtonState(int alertIndex) {
    buttonTappedStates[alertIndex] = !(buttonTappedStates[alertIndex] ?? false);
  }

  // Get button text for a specific alert
  String getButtonText(int alertIndex, BuildContext context) {
    return isButtonTapped(alertIndex)
        ? AppStrings.navigate(context)
        : AppStrings.iCanHelp(context);
  }

  // Get button color for a specific alert
  Color getButtonColor(int alertIndex) {
    return isButtonTapped(alertIndex) ? Colors.white : AppColors.red;
  }

  // Get list of nearby alerts
  List<NearbyAlertUser> alerts(BuildContext context) {
    return nearbyAlerts;
  }
}
