import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/controllers/forgot_password_controller.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';

// Mocks
class MockAuthRepo extends AuthRepo {
  final Future<Map<String, dynamic>> Function(Map<String, dynamic> body)?
  mockForgotPassword;
  final Future<Map<String, dynamic>> Function(Map<String, dynamic> body)?
  mockCreatePassword;

  MockAuthRepo({this.mockForgotPassword, this.mockCreatePassword});

  @override
  Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> body) async {
    if (mockForgotPassword != null) {
      return mockForgotPassword!(body);
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> createPassword(Map<String, dynamic> body) async {
    if (mockCreatePassword != null) {
      return mockCreatePassword!(body);
    }
    return {};
  }
}

class MockUserPreferences extends UserPreferences {
  // Not used in forgot password flow explicitly but good to have
}

class TestableForgotPasswordController extends ForgotPasswordController {
  TestableForgotPasswordController({super.authRepo, super.prefs});

  @override
  void showLoader(BuildContext context) {}

  @override
  void hideLoader(BuildContext context) {}

  @override
  void showToast(String msg) {}

  @override
  void showAppSnackbar(BuildContext context, String message) {}

  @override
  void navigateToVerifyOtp(BuildContext context) {}

  @override
  void navigateToLogin(BuildContext context) {}
}

class FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ForgotPasswordController Tests', () {
    late TestableForgotPasswordController controller;
    late MockAuthRepo mockAuthRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('Initial state is correct', () {
      controller = TestableForgotPasswordController();
      expect(controller.passwordController.text, isEmpty);
      expect(controller.confirmPasswordController.text, isEmpty);
      expect(controller.phoneController.value.isoCode, equals(IsoCode.ES));
      expect(controller.obscurePassword.value, isTrue);
      expect(controller.obscureConfirmPassword.value, isTrue);
    });

    test('toggle methods work', () {
      controller = TestableForgotPasswordController();

      controller.togglePasswordVisibility();
      expect(controller.obscurePassword.value, isFalse);

      controller.toggleConfirmPasswordVisibility();
      expect(controller.obscureConfirmPassword.value, isFalse);
    });

    test('forgotPassword calls repo with correct data', () async {
      bool called = false;
      mockAuthRepo = MockAuthRepo(
        mockForgotPassword: (body) async {
          called = true;
          expect(body['phoneNo'], equals('+34123456789'));
          return {'status': true, 'message': 'OTP Sent'};
        },
      );

      controller = TestableForgotPasswordController(authRepo: mockAuthRepo);
      controller.phoneController.value = const PhoneNumber(
        isoCode: IsoCode.ES,
        nsn: '123456789',
      );

      await controller.forgotPassword(FakeContext());

      expect(called, isTrue);
      expect(
        controller.phoneController.value.nsn,
        isEmpty,
      ); // Clears after success
    });

    test('createPassword calls repo with correct data', () async {
      bool called = false;
      mockAuthRepo = MockAuthRepo(
        mockCreatePassword: (body) async {
          called = true;
          expect(body['phoneNo'], equals('+34123456789'));
          expect(body['newPassword'], equals('new_pass'));
          return {'status': true, 'message': 'Password Created'};
        },
      );

      controller = TestableForgotPasswordController(authRepo: mockAuthRepo);
      controller.phoneController.value = const PhoneNumber(
        isoCode: IsoCode.ES,
        nsn: '123456789',
      );
      controller.passwordController.text = 'new_pass';

      await controller.createPassword(FakeContext());

      expect(called, isTrue);
      expect(
        controller.passwordController.text,
        isEmpty,
      ); // Clears after success
    });
  });
}
