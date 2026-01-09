import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/controllers/verify_otp_controller.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';

// Mocks
class MockAuthRepo extends AuthRepo {
  final Future<MapSD> Function(MapSD body)? mockVerifyOtp;
  final Future<MapSD> Function(MapSD body)? mockResendOtp;

  MockAuthRepo({this.mockVerifyOtp, this.mockResendOtp});

  @override
  Future<MapSD> verifyOtp(MapSD body) async {
    if (mockVerifyOtp != null) {
      return mockVerifyOtp!(body);
    }
    return {};
  }

  @override
  Future<MapSD> resendOtp(MapSD body) async {
    if (mockResendOtp != null) {
      return mockResendOtp!(body);
    }
    return {'status': true, 'message': 'Resent'};
  }
}

class MockUserPreferences extends UserPreferences {
  bool isLoggedIn = false;
  String? token;
  String? userId;

  @override
  Future<void> setIsLoggedIn(bool isLoggedIn) async {
    this.isLoggedIn = isLoggedIn;
  }

  @override
  Future<void> setToken(String authToken) async {
    token = authToken;
  }

  @override
  Future<void> setUserId(String id) async {
    userId = id;
  }
}

class TestableVerifyOtpController extends VerifyOtpController {
  TestableVerifyOtpController({super.authRepo, super.prefs});

  @override
  void showLoader(BuildContext context) {}

  @override
  void hideLoader(BuildContext context) {}

  @override
  void showToast(String msg) {}

  @override
  void showAppToast(String msg) {}
}

class FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VerifyOtpController Tests', () {
    late TestableVerifyOtpController controller;
    late MockAuthRepo mockAuthRepo;
    late MockUserPreferences mockPrefs;

    setUp(() {
      Get.testMode = true;
      mockPrefs = MockUserPreferences();
    });

    test('Initial state starts timer', () {
      controller = TestableVerifyOtpController(prefs: mockPrefs);

      expect(controller.otpController.text, isEmpty);
      expect(controller.countdown.value, equals(30));
      expect(controller.isTimerActive, isTrue);

      controller.stopTimer(); // cleanup
    });

    test('Timer counts down', () async {
      controller = TestableVerifyOtpController(prefs: mockPrefs);
      controller
          .startTimer(); // Manually start timer as onInit isn't auto-called

      // Wait for a few seconds to verify countdown
      await Future.delayed(const Duration(seconds: 2));
      expect(controller.countdown.value, lessThan(30));

      controller.stopTimer();
    });

    test('verifyOtp calls repo with correct data', () async {
      bool verifyCalled = false;
      mockAuthRepo = MockAuthRepo(
        mockVerifyOtp: (body) async {
          verifyCalled = true;
          expect(body['phoneNo'], equals('+34123456789'));
          expect(body['otp'], equals('123456'));
          return {
            'status': true,
            'message': 'Success',
            'token': 'mock_token',
            'data': {
              'id': 'user_id',
              'identityVerification': {'status': 'pending'},
            },
          };
        },
      );

      controller = TestableVerifyOtpController(
        authRepo: mockAuthRepo,
        prefs: mockPrefs,
      );

      controller.otpController.text = '123456';

      // We generally avoid real navigation in unit tests.
      // Since context.go/push will run, we expect an error or need to mock GoRouter.
      // For now, we are testing the logic block, so we'll wrap to ignore router error.
      try {
        await controller.verifyOtp(FakeContext(), phoneNumber: '+34123456789');
      } catch (e) {
        // Expected GoRouter error if context is Fake
      }

      expect(verifyCalled, isTrue);
      // Logic inside success block
      expect(mockPrefs.isLoggedIn, isTrue);
      expect(mockPrefs.token, equals('mock_token'));
      expect(mockPrefs.userId, equals('user_id'));
    });

    test('resendOtp does not call repo if timer active', () async {
      bool resendCalled = false;
      mockAuthRepo = MockAuthRepo(
        mockResendOtp: (body) async {
          resendCalled = true;
          return {};
        },
      );

      controller = TestableVerifyOtpController(
        authRepo: mockAuthRepo,
        prefs: mockPrefs,
      );

      // Countdown is 30 initially
      await controller.resendOtp(FakeContext(), phoneNumber: '+34123456789');

      expect(resendCalled, isFalse);
      controller.stopTimer();
    });
  });
}
