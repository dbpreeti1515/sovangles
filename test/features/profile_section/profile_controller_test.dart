import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/common_controller/profile_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/data/data sources/local/user_prefrence.dart';
import 'package:flutter/material.dart';

class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function()? mockLogout;
  final Future<Map<String, dynamic>> Function()? mockDeleteAccount;
  final Future<Map<String, dynamic>> Function()? mockStartVeriffSession;

  MockProfileRepo({
    this.mockLogout,
    this.mockDeleteAccount,
    this.mockStartVeriffSession,
  });

  @override
  Future<Map<String, dynamic>> logout(Map<String, dynamic> body) async {
    if (mockLogout != null) return mockLogout!();
    return {'status': true, 'message': 'Logout successfully!'};
  }

  @override
  Future<Map<String, dynamic>> deleteAccount() async {
    if (mockDeleteAccount != null) return mockDeleteAccount!();
    return {'status': true, 'message': 'Account deleted successfully!'};
  }

  @override
  Future<Map<String, dynamic>> startVeriffSession() async {
    if (mockStartVeriffSession != null) return mockStartVeriffSession!();
    return {'success': true, 'verificationUrl': 'https://veriff.com/session'};
  }
}

class MockUserPreferences extends Fake implements UserPreferences {
  @override
  Future<String?> getToken() async => 'mock_token';
  @override
  Future<void> clearAll() async {}
  @override
  Future<void> removeIsLoggedIn() async {}
  @override
  Future<void> removeToken() async {}
  @override
  Future<void> removeUserData() async {}
  @override
  Future<void> setIsFirstTime(bool value) async {}
}

class TestableProfileController extends ProfileController {
  TestableProfileController({super.prefs, super.profileRepo});

  bool loaderShown = false;
  bool loaderHidden = false;
  String? toastMsg;
  String? navigatedRoute;
  int? animatedToIndex;

  @override
  void showLoader(BuildContext context) => loaderShown = true;
  @override
  void hideLoader(BuildContext context) => loaderHidden = true;
  @override
  void showToast(String msg) => toastMsg = msg;
  @override
  void goRoute(BuildContext context, String route) => navigatedRoute = route;
  @override
  Future<dynamic> pushRoute(
    BuildContext context,
    String route, {
    Object? extra,
  }) async {
    navigatedRoute = route;
    return true; // Return true as if webview was closed successfully
  }

  @override
  void animatePage(int index) => animatedToIndex = index;
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  group('ProfileController Tests', () {
    late TestableProfileController controller;
    late MockProfileRepo mockRepo;
    late MockUserPreferences mockPrefs;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockProfileRepo();
      mockPrefs = MockUserPreferences();
      // NotificationController needs to be initialized because it's used in ProfileController
      // Get.put(NotificationController());
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state is correct', () {
      controller = TestableProfileController(
        prefs: mockPrefs,
        profileRepo: mockRepo,
      );
      expect(controller.selectedTab.value, 0);
      expect(controller.isLoading.value, isFalse);
    });

    test('changeTab updates state and animates page', () {
      controller = TestableProfileController(
        prefs: mockPrefs,
        profileRepo: mockRepo,
      );
      // Mock PageController because onInit is called by GetX normally,
      // but we might need to manually trigger it or mock the animatePage method.
      // Since we overrode animatePage, we don't need real PageController.

      controller.changeTab(1);
      expect(controller.selectedTab.value, 1);
      expect(controller.animatedToIndex, 1);
    });

    test('logout clears preferences and navigates', () async {
      controller = TestableProfileController(
        prefs: mockPrefs,
        profileRepo: mockRepo,
      );

      await controller.logout(MockBuildContext());

      expect(controller.loaderShown, isTrue);
      expect(controller.loaderHidden, isTrue);
      expect(controller.navigatedRoute, isNotNull); // AppConstants.loginRoute
      expect(controller.toastMsg, contains('Logout successfully'));
    });

    test('deleteAccount clears preferences and navigates', () async {
      controller = TestableProfileController(
        prefs: mockPrefs,
        profileRepo: mockRepo,
      );

      await controller.deleteAccount(MockBuildContext());

      expect(controller.loaderShown, isTrue);
      expect(controller.loaderHidden, isTrue);
      expect(controller.navigatedRoute, isNotNull); // AppConstants.signupRoute
      expect(controller.toastMsg, contains('Account deleted successfully'));
    });

    test('startVerificationFlow pushes webview route', () async {
      controller = TestableProfileController(
        prefs: mockPrefs,
        profileRepo: mockRepo,
      );

      await controller.startVerificationFlow(MockBuildContext());

      expect(controller.loaderShown, isTrue);
      expect(
        controller.navigatedRoute,
        isNotNull,
      ); // AppConstants.veriffWebViewRoute
    });
  });
}
