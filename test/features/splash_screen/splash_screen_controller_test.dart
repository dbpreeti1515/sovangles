import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sovangels/features/splash_screen/controllers/splash_screen_controller.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/data/services/chat_service.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:flutter/material.dart';

class MockUserPreferences extends Fake implements UserPreferences {
  bool? loggedIn;
  String? userId;

  @override
  Future<bool> getIsLoggedIn() async => loggedIn ?? false;

  @override
  Future<String?> getUserId() async => userId;
}

class MockChatService extends Fake implements ChatService {
  String? initializedUserId;
  bool connected = false;

  @override
  void initializeSocket(String userId) {
    initializedUserId = userId;
  }

  @override
  Future<void> waitUntilConnected() async {
    connected = true;
  }
}

class TestableSplashScreenController extends SplashScreenController {
  TestableSplashScreenController({super.prefs, super.chatService});

  bool logoPrecached = false;
  String? navigatedRoute;
  bool? locationServiceEnabled;
  LocationPermission? permissionStatus;

  @override
  Future<void> precacheLogo(BuildContext context) async {
    logoPrecached = true;
  }

  @override
  void goRoute(BuildContext context, String route, {Object? extra}) {
    navigatedRoute = route;
  }

  @override
  Future<bool> isLocationServiceEnabled() async =>
      locationServiceEnabled ?? true;

  @override
  Future<LocationPermission> checkPermission() async =>
      permissionStatus ?? LocationPermission.always;
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  group('SplashScreenController Tests', () {
    late TestableSplashScreenController controller;
    late MockUserPreferences mockPrefs;
    late MockChatService mockChatService;

    setUp(() {
      Get.testMode = true;
      mockPrefs = MockUserPreferences();
      mockChatService = MockChatService();
      controller = TestableSplashScreenController(
        prefs: mockPrefs,
        chatService: mockChatService,
      );
    });

    tearDown(() {
      Get.reset();
    });

    test('startSplashTimer navigates to signup when not logged in', () async {
      mockPrefs.loggedIn = false;

      controller.startSplashTimer(MockBuildContext(), duration: Duration.zero);

      await Future.delayed(Duration(milliseconds: 100));

      expect(controller.logoPrecached, isTrue);
      expect(controller.navigatedRoute, AppConstants.signupRoute);
    });

    test(
      'startSplashTimer navigates to bottomBar when logged in with permission',
      () async {
        mockPrefs.loggedIn = true;
        mockPrefs.userId = 'user_123';
        controller.locationServiceEnabled = true;
        controller.permissionStatus = LocationPermission.always;

        controller.startSplashTimer(
          MockBuildContext(),
          duration: Duration.zero,
        );

        await Future.delayed(Duration(milliseconds: 100));

        expect(mockChatService.initializedUserId, 'user_123');
        expect(mockChatService.connected, isTrue);
        expect(controller.navigatedRoute, AppConstants.bottomBarRoute);
      },
    );

    test(
      'startSplashTimer navigates to locationAccess when no permission',
      () async {
        mockPrefs.loggedIn = true;
        controller.locationServiceEnabled = false;

        controller.startSplashTimer(
          MockBuildContext(),
          duration: Duration.zero,
        );

        await Future.delayed(Duration(milliseconds: 100));

        expect(controller.navigatedRoute, AppConstants.locationAccesRoute);
      },
    );
  });
}
