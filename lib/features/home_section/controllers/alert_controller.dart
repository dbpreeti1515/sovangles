import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class AlertController extends GetxController {
  // Track which alert buttons have been tapped by alert index
  final RxMap<int, bool> buttonTappedStates = <int, bool>{}.obs;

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

  List<EmergencyAlert> alerts(BuildContext context) => [
    EmergencyAlert(
      name: 'Brooklyn Simmons',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 87.0,
      status: AppStrings.active(context),
      location: '8502 Preston Rd. Inglewood, Maine 98380',
      distance: '0.3 km away',
      respondingCount: 3,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: AppStrings.active(context),
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '1 km away',
      respondingCount: 0,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: AppStrings.resolved(context),
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '0.3 km away',
      respondingCount: 10,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: AppStrings.resolved(context),
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '0.3 km away',
      respondingCount: 10,
    ),
    EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: AppStrings.resolved(context),
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '0.3 km away',
      respondingCount: 10,
    ),
     EmergencyAlert(
      name: 'Savannah Nguyen',
      profileImageUrl: '', // Add your image asset path here
      trustPercentage: 17.0,
      status: AppStrings.resolved(context),
      location: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
      distance: '0.3 km away',
      respondingCount: 10,
    ),
  ];
}

// Alert data model
class EmergencyAlert {
  final String name;
  final String profileImageUrl;
  final double trustPercentage;
  final String status;
  final String location;
  final String distance;
  final int respondingCount;

  EmergencyAlert({
    required this.name,
    required this.profileImageUrl,
    required this.trustPercentage,
    required this.status,
    required this.location,
    required this.distance,
    required this.respondingCount,
  });
}
