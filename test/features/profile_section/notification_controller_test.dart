import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/notification_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/data/data sources/local/user_prefrence.dart';

class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function()? mockGetNotificationSettings;
  final Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
  mockUpdateNotificationSettings;

  MockProfileRepo({
    this.mockGetNotificationSettings,
    this.mockUpdateNotificationSettings,
  });

  @override
  Future<Map<String, dynamic>> getNotificationSettings() async {
    if (mockGetNotificationSettings != null) {
      return mockGetNotificationSettings!();
    }
    return {'status': false};
  }

  @override
  Future<Map<String, dynamic>> updateNotificationSettings(
    Map<String, dynamic> body,
  ) async {
    if (mockUpdateNotificationSettings != null) {
      return mockUpdateNotificationSettings!(body);
    }
    return {'status': false};
  }
}

class MockUserPreferences extends Fake implements UserPreferences {
  bool _managed = false;
  @override
  Future<bool> getUserManagedNotifications() async => _managed;
  @override
  Future<void> setUserManagedNotifications(bool value) async =>
      _managed = value;
}

void main() {
  group('NotificationController Tests', () {
    late NotificationController controller;
    late MockProfileRepo mockRepo;
    late MockUserPreferences mockPrefs;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockProfileRepo();
      mockPrefs = MockUserPreferences();
    });

    tearDown(() {
      Get.reset();
    });

    test('getNotificationSettings updates UI state', () async {
      mockRepo = MockProfileRepo(
        mockGetNotificationSettings: () async => {
          'status': true,
          'data': {'nearByIncidents': true, 'trustScoreChanges': false},
        },
      );

      controller = NotificationController(
        profileRepo: mockRepo,
        userPreferences: mockPrefs,
      );
      await controller.getNotificationSettings();

      expect(controller.nearbyIncidents.value, isTrue);
      expect(controller.trustScoreChanges.value, isFalse);
    });

    test('toggleNearbyIncidents updates backend and pref flag', () async {
      mockRepo = MockProfileRepo(
        mockUpdateNotificationSettings: (body) async => {
          'status': true,
          'data': body,
        },
      );

      controller = NotificationController(
        profileRepo: mockRepo,
        userPreferences: mockPrefs,
      );
      controller.isNotificationPermissionGranted.value = true;

      await controller.toggleNearbyIncidents(true);

      expect(controller.nearbyIncidents.value, isTrue);
      expect(await mockPrefs.getUserManagedNotifications(), isTrue);
    });
  });
}
