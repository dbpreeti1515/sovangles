import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/controllers/signup_controller.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';

// Mocks
class MockAuthRepo extends AuthRepo {
  final Future<MapSD> Function(MapSD body)? mockSignUp;

  MockAuthRepo({this.mockSignUp});

  @override
  Future<MapSD> signUp(MapSD body) async {
    if (mockSignUp != null) {
      return mockSignUp!(body);
    }
    return {};
  }
}

class MockUserPreferences extends UserPreferences {
  // Implementation not strictly needed for signup test unless logic changes
}

class TestableSignupController extends SignUpController {
  TestableSignupController({super.authRepo, super.prefs});

  @override
  Future<String> getFirebaseToken() async {
    return 'mock_firebase_token';
  }

  @override
  void showLoader(BuildContext context) {}

  @override
  void hideLoader(BuildContext context) {}
}

class FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => true; // Ensure logic inside mounted check runs
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SignupController Tests', () {
    late TestableSignupController controller;
    late MockAuthRepo mockAuthRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('Initial state is correct', () {
      controller = TestableSignupController();
      expect(controller.nameController.text, isEmpty);
      expect(controller.emailController.text, isEmpty);
      expect(controller.passwordController.text, isEmpty);
      expect(controller.confirmPasswordController.text, isEmpty);
      expect(controller.phoneController.value.isoCode, equals(IsoCode.ES));
      expect(controller.checkBox.value, isFalse);
    });

    test('toggle methods work correctly', () {
      controller = TestableSignupController();

      // Password visibility
      expect(controller.obscurePassword.value, isFalse);
      controller.togglePasswordVisibility();
      expect(controller.obscurePassword.value, isTrue);

      // Confirm Password visibility
      expect(controller.obscureConfirmPassword.value, isFalse);
      controller.toggleConfirmPasswordVisibility();
      expect(controller.obscureConfirmPassword.value, isTrue);
    });

    test('clearControllers resets all fields', () {
      controller = TestableSignupController();
      controller.nameController.text = "Test";
      controller.emailController.text = "test@example.com";
      controller.checkBox.value = true;

      controller.clearControllers();

      expect(controller.nameController.text, isEmpty);
      expect(controller.emailController.text, isEmpty);
      expect(controller.checkBox.value, isFalse);
    });

    test('signUp calls repo with correct data', () async {
      bool signUpCalled = false;
      mockAuthRepo = MockAuthRepo(
        mockSignUp: (body) async {
          signUpCalled = true;
          expect(body['fullName'], equals('Test User'));
          expect(body['email'], equals('test@test.com'));
          expect(body['password'], equals('password123'));
          expect(body['deviceToken'], equals('mock_firebase_token'));

          return {'status': false, 'message': 'Test Failure'};
        },
      );

      controller = TestableSignupController(authRepo: mockAuthRepo);

      // Setup data
      controller.nameController.text = "test user";
      controller.emailController.text = "test@test.com";
      controller.passwordController.text = "password123";
      controller.phoneController.value = const PhoneNumber(
        isoCode: IsoCode.ES,
        nsn: '123456789',
      );

      await controller.signUp(FakeContext());

      expect(signUpCalled, isTrue);
    });
  });
}
