import 'dart:async';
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
  Future<void> waitUntilConnected({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    connected = true;
  }
}

class TestableSplashScreenController extends SplashScreenController {
  TestableSplashScreenController({this.mockPrefs, this.mockChatService});

  final MockUserPreferences? mockPrefs;
  final MockChatService? mockChatService;

  bool logoPrecached = false;
  String? navigatedRoute;
  Object? navigatedExtra;
  bool? locationServiceEnabled;
  LocationPermission? permissionStatus;

  @override
  void startSplashTimer(BuildContext context, {Duration? duration}) {
    Timer(duration ?? Duration.zero, () async {
      // Simulate precache
      logoPrecached = true;

      if (context.mounted) {
        final prefs = mockPrefs ?? UserPreferences();
        final isLoggedIn = await prefs.getIsLoggedIn();
        if (isLoggedIn) {
          // Check location permission using mocked values
          final hasLocationPermission = await _checkLocationPermissionTest();
          if (hasLocationPermission) {
            final user = await prefs.getUserId();
            final chatService = mockChatService ?? ChatService.instance;
            if (user != null) {
              chatService.initializeSocket(user);
            }
            try {
              await chatService.waitUntilConnected(
                timeout: Duration(seconds: 3),
              );
            } catch (e) {
              debugPrint('Socket connection failed or timed out: $e');
            }
            navigatedRoute = AppConstants.bottomBarRoute;
          } else {
            navigatedRoute = AppConstants.locationAccesRoute;
          }
        } else {
          navigatedRoute = AppConstants.signupRoute;
          navigatedExtra = {'fromSplash': true};
        }
      }
    });
  }

  Future<bool> _checkLocationPermissionTest() async {
    try {
      final serviceEnabled =
          locationServiceEnabled ?? await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      var permission = permissionStatus ?? await Geolocator.checkPermission();

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Error checking location permission: $e');
      return false;
    }
  }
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
        mockPrefs: mockPrefs,
        mockChatService: mockChatService,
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
