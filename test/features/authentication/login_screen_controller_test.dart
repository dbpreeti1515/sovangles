import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/controllers/login_screen_controller.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';

// Mocks
class MockAuthRepo extends AuthRepo {
  final Future<MapSD> Function(MapSD body)? mockLogin;

  MockAuthRepo({this.mockLogin});

  @override
  Future<MapSD> login(MapSD body) async {
    if (mockLogin != null) {
      return mockLogin!(body);
    }
    return {};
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

class TestableLoginScreenController extends LoginScreenController {
  TestableLoginScreenController({super.authRepo, super.prefs});

  @override
  Future<String> getFirebaseToken() async {
    return 'mock_firebase_token';
  }

  @override
  void showLoader(BuildContext context) {
    // Mock override - do nothing to prevent errors
  }

  @override
  void hideLoader(BuildContext context) {
    // Mock override - do nothing to prevent errors
  }
}

class FakeContext extends Fake implements BuildContext {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LoginScreenController Tests', () {
    late TestableLoginScreenController controller;
    late MockAuthRepo mockAuthRepo;
    late MockUserPreferences mockPrefs;

    setUp(() {
      Get.testMode = true; // Enable GetX test mode
      mockPrefs = MockUserPreferences();
    });

    test('Initial state is correct', () {
      mockAuthRepo = MockAuthRepo();
      controller = TestableLoginScreenController(
        authRepo: mockAuthRepo,
        prefs: mockPrefs,
      );

      expect(controller.phoneController.value.isoCode, equals(IsoCode.ES));
      expect(controller.passwordController.text, isEmpty);
      expect(controller.obscurePassword.value, isFalse);
    });

    test('togglePasswordVisibility toggles the flag', () {
      mockAuthRepo = MockAuthRepo();
      controller = TestableLoginScreenController(
        authRepo: mockAuthRepo,
        prefs: mockPrefs,
      );

      controller.togglePasswordVisibility();
      expect(controller.obscurePassword.value, isTrue);

      controller.togglePasswordVisibility();
      expect(controller.obscurePassword.value, isFalse);
    });

    test('Login calls authRepo with correct data', () async {
      bool loginCalled = false;
      mockAuthRepo = MockAuthRepo(
        mockLogin: (body) async {
          loginCalled = true;
          // Verify body content
          // phoneController returns +<countryCode><nsn>
          // Spain is 34.
          expect(body['phoneNo'], contains('34'));
          expect(body['password'], equals('password123'));
          expect(body['deviceToken'], equals('mock_firebase_token'));

          return {
            'status': false,
            'message': 'Test FailureToPreventNavigation',
          };
        },
      );

      controller = TestableLoginScreenController(
        authRepo: mockAuthRepo,
        prefs: mockPrefs,
      );

      // Setup data without UI interaction
      controller.phoneController.value = const PhoneNumber(
        isoCode: IsoCode.ES,
        nsn: '123456789',
      );
      controller.passwordController.text = 'password123';

      await controller.login(FakeContext());

      // Assert
      expect(loginCalled, isTrue);
    });
  });
}
