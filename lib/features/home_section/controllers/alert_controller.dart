import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/models/nearby_alerts_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class AlertController extends GetxController {
  // Repository for network calls
  final HomeRepo _homeRepo = HomeRepo();

  /// Tracks toggled help buttons keyed by alert id
  final RxMap<String, bool> buttonTappedStates = <String, bool>{}.obs;

  /// Nearby alerts from API
  final RxList<NearbyAlertItem> nearbyAlerts = <NearbyAlertItem>[].obs;

  /// Loading state while fetching alerts
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNearbyAlerts();
  }

  /// Pull nearby alerts from the server and populate the observable list.
  Future<void> fetchNearbyAlerts() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await _homeRepo.nearbyAlerts();
      if (response['status'] == true && response['data'] is List) {
        final model = NearbyAlertsModel.fromJson(response);
        nearbyAlerts.assignAll(model.data);
      } else {
        nearbyAlerts.clear();
        log("Failed to fetch nearby alerts: ${response['message']}");
      }
    } catch (e) {
      nearbyAlerts.clear();
      log("Error fetching nearby alerts: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Get button state for a specific alert
  bool isButtonTapped(String alertId) {
    return buttonTappedStates[alertId] ?? false;
  }

  // Toggle button state for a specific alert
  void toggleButtonState(String alertId) {
    buttonTappedStates[alertId] = !(buttonTappedStates[alertId] ?? false);
  }

  // Get button text for a specific alert
  String getButtonText(String alertId, BuildContext context) {
    return isButtonTapped(alertId)
        ? AppStrings.navigate(context)
        : AppStrings.iCanHelp(context);
  }

  // Get button color for a specific alert
  Color getButtonColor(String alertId) {
    return isButtonTapped(alertId) ? Colors.white : AppColors.red;
  }
}
