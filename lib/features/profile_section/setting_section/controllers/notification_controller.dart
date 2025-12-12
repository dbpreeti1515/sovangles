import 'dart:developer';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

class NotificationController extends GetxController {
  final RxBool nearbyIncidents = false.obs;
  final RxBool trustScoreChanges = false.obs;

  void toggleNearbyIncidents(bool value) {
    nearbyIncidents.value = value;
    updateNotificationSettings();
  }

  void toggleTrustScoreChanges(bool value) {
    trustScoreChanges.value = value;
    updateNotificationSettings();
  }

  // ~~~~~~~~~~~~~~~~~~~~~~~~~~~ Repostories ~~~~~~~~~~~~~~~~~~~~~~~~~~~
  final ProfileRepo profileRepo = ProfileRepo();

  // *************************** Api Calling ***************************

  Future<void> getNotificationSettings() async {
    try {
      final respose = await profileRepo.getNotificationSettings();
      if (respose['status'] == true) {
        nearbyIncidents.value = respose['data']['nearByIncidents'] ?? false;
        trustScoreChanges.value = respose['data']['trustScoreChanges'] ?? false;
      }
    } catch (e) {
      log('Error getting notification settings: $e');
    }
  }

  Future<void> updateNotificationSettings() async {
    try {
      final body = {
        "nearByIncidents": nearbyIncidents.value,
        "trustScoreChanges": trustScoreChanges.value,
      };
      final respose = await profileRepo.updateNotificationSettings(body);
      if (respose['status'] == true) {
        nearbyIncidents.value = respose['data']['nearByIncidents'];
        trustScoreChanges.value = respose['data']['trustScoreChanges'];
      }
    } catch (e, st) {
      log('Error updating notification settings: $e');
      log('Stack trace: $st');
    }
  }

  @override
  void onInit() {
    super.onInit();
    getNotificationSettings();
  }
}
