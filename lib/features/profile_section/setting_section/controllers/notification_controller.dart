import 'dart:developer';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/data/data sources/local/user_prefrence.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

class NotificationController extends GetxController
    with WidgetsBindingObserver {
  // ---------------- State ----------------
  final RxBool nearbyIncidents = false.obs;
  final RxBool trustScoreChanges = false.obs;

  final RxBool isUpdatingNearby = false.obs;
  final RxBool isUpdatingTrustScore = false.obs;

  final RxBool isNotificationPermissionGranted = false.obs;
  final RxString permissionMessage = ''.obs;

  late final ProfileRepo profileRepo;
  late final UserPreferences userPreferences;

  NotificationController({
    ProfileRepo? profileRepo,
    UserPreferences? userPreferences,
  }) {
    this.profileRepo = profileRepo ?? ProfileRepo();
    this.userPreferences = userPreferences ?? UserPreferences();
  }

  // ---------------- User Preference Flag ----------------
  Future<bool> hasUserManagedNotifications() async {
    return await userPreferences.getUserManagedNotifications();
  }

  Future<void> markUserManagedNotifications() async {
    await userPreferences.setUserManagedNotifications(true);
  }

  // ---------------- User Toggles ----------------

  Future<void> toggleNearbyIncidents(bool value) async {
    if (!isNotificationPermissionGranted.value) return;
    if (isUpdatingNearby.value) return;

    isUpdatingNearby.value = true;

    try {
      nearbyIncidents.value = value;
      await markUserManagedNotifications();
      await updateNotificationSettings();
    } finally {
      isUpdatingNearby.value = false;
    }
  }

  Future<void> toggleTrustScoreChanges(bool value) async {
    if (!isNotificationPermissionGranted.value) return;
    if (isUpdatingTrustScore.value) return; // 🔒 lock

    isUpdatingTrustScore.value = true;

    try {
      trustScoreChanges.value = value;
      await markUserManagedNotifications();
      await updateNotificationSettings();
    } finally {
      isUpdatingTrustScore.value = false;
    }
  }

  // ---------------- Permission ----------------

  Future<void> checkNotificationPermission() async {
    final status = await Permission.notification.status;
    isNotificationPermissionGranted.value = status.isGranted;

    permissionMessage.value = status.isGranted
        ? ''
        : 'Notifications are disabled. Enable notification permission to receive alerts.';
  }

  Future<void> openNotificationSettings() async {
    await openAppSettings();
  }

  // ---------------- Sync Logic (CORE) ----------------

  Future<void> syncPermissionWithBackend() async {
    await checkNotificationPermission();

    /// ❌ Permission revoked → force backend false
    if (!isNotificationPermissionGranted.value) {
      if (nearbyIncidents.value || trustScoreChanges.value) {
        nearbyIncidents.value = false;
        trustScoreChanges.value = false;
        await updateNotificationSettings();
      }
      return;
    }

    /// ✅ Permission granted
    /// 🔥 Auto-enable ONLY if user NEVER managed settings
    final hasUserManaged = await hasUserManagedNotifications();
    if (!hasUserManaged && !nearbyIncidents.value && !trustScoreChanges.value) {
      nearbyIncidents.value = true;
      trustScoreChanges.value = true;
      await updateNotificationSettings();
    }
  }

  // ---------------- API ----------------

  Future<void> getNotificationSettings() async {
    try {
      final response = await profileRepo.getNotificationSettings();
      if (response['status'] == true) {
        nearbyIncidents.value = response['data']['nearByIncidents'] ?? false;
        trustScoreChanges.value =
            response['data']['trustScoreChanges'] ?? false;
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

      log('Updating notification settings: $body');

      final response = await profileRepo.updateNotificationSettings(body);

      if (response['status'] == true) {
        final data = response['data'];

        // 🔥 Sync UI state with backend response
        nearbyIncidents.value =
            data['nearByIncidents'] ?? nearbyIncidents.value;
        trustScoreChanges.value =
            data['trustScoreChanges'] ?? trustScoreChanges.value;

        log('Notification settings updated successfully: $data');
      } else {
        log('Failed to update notification settings: $response');
      }
    } catch (e, st) {
      log('Error updating notification settings: $e');
      log('StackTrace: $st');
    }
  }

  // ---------------- Lifecycle ----------------

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    getNotificationSettings().then((_) {
      syncPermissionWithBackend();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      syncPermissionWithBackend();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
