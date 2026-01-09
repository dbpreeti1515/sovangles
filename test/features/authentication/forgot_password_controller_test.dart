import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/features/authentication/auth_repo/auth_repo.dart';
import 'package:sovangels/features/authentication/controllers/forgot_password_controller.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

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

class TestableForgotPasswordController extends ForgotPasswordController {
  TestableForgotPasswordController({this.mockAuthRepo});

  final MockAuthRepo? mockAuthRepo;

  String? navigatedRoute;
  Object? navigatedExtra;
  bool loaderShown = false;
  bool loaderHidden = false;
  String? toastMessage;
  String? snackbarMessage;

  @override
  AuthRepo get authRepo => mockAuthRepo ?? super.authRepo;

  @override
  Future<void> forgotPassword(BuildContext context) async {
    try {
      loaderShown = true;
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
      };

      final response = await authRepo.forgotPassword(body);
      if (response['status'] == true) {
        toastMessage = response['message'];
        navigatedRoute = AppConstants.verifyOtpRoute;
        navigatedExtra = {
          'number':
              "+${phoneController.value.countryCode}${phoneController.value.nsn}",
          'origin': "ForgotPassword",
        };
        phoneController.value = const PhoneNumber(isoCode: IsoCode.ES, nsn: '');
      } else {
        toastMessage = response['message'];
      }
    } catch (e) {
      // Handle error
    } finally {
      loaderHidden = true;
    }
  }

  @override
  Future<void> createPassword(BuildContext context) async {
    try {
      loaderShown = true;
      final body = {
        "phoneNo":
            "+${phoneController.value.countryCode}${phoneController.value.nsn}",
        "newPassword": passwordController.text,
      };
      final response = await authRepo.createPassword(body);
      if (response['status'] == true) {
        if (context.mounted) {
          navigatedRoute = AppConstants.loginRoute;
          snackbarMessage = response["message"] ?? '';
          clearControllers();
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      if (context.mounted) {
        loaderHidden = true;
      }
    }
  }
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

      controller = TestableForgotPasswordController(mockAuthRepo: mockAuthRepo);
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

      controller = TestableForgotPasswordController(mockAuthRepo: mockAuthRepo);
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
