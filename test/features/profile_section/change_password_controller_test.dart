import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/change_password_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

// Fakes
class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
  mockUpdatePassword;

  MockProfileRepo({this.mockUpdatePassword});

  @override
  Future<Map<String, dynamic>> updatePassword(Map<String, dynamic> body) async {
    if (mockUpdatePassword != null) {
      return mockUpdatePassword!(body);
    }
    return {'status': false, 'message': 'Mock Not Set'};
  }
}

class TestableChangePasswordController extends ChangePasswordController {
  TestableChangePasswordController({super.profileRepo});

  @override
  void showLoader(context) {}

  @override
  void hideLoader(context) {}
}

void main() {
  group('ChangePasswordController Tests', () {
    late TestableChangePasswordController controller;
    late MockProfileRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state is correct', () {
      controller = TestableChangePasswordController();
      expect(controller.isCurrentPasswordVisible.value, isFalse);
      expect(controller.isNewPasswordVisible.value, isFalse);
      expect(controller.isConfirmPasswordVisible.value, isFalse);
    });

    test('toggleCurrentPasswordVisibility toggles state', () {
      controller = TestableChangePasswordController();
      expect(controller.isCurrentPasswordVisible.value, isFalse);

      controller.toggleCurrentPasswordVisibility();
      expect(controller.isCurrentPasswordVisible.value, isTrue);

      controller.toggleCurrentPasswordVisibility();
      expect(controller.isCurrentPasswordVisible.value, isFalse);
    });

    test('toggleNewPasswordVisibility toggles state', () {
      controller = TestableChangePasswordController();
      expect(controller.isNewPasswordVisible.value, isFalse);

      controller.toggleNewPasswordVisibility();
      expect(controller.isNewPasswordVisible.value, isTrue);
    });

    test('toggleConfirmPasswordVisibility toggles state', () {
      controller = TestableChangePasswordController();
      expect(controller.isConfirmPasswordVisible.value, isFalse);

      controller.toggleConfirmPasswordVisibility();
      expect(controller.isConfirmPasswordVisible.value, isTrue);
    });

    test('clearAllControllers clears all fields', () {
      controller = TestableChangePasswordController();
      controller.currentPasswordController.text = 'old123';
      controller.newPasswordController.text = 'new123';
      controller.confirmPasswordController.text = 'new123';
      controller.isCurrentPasswordVisible.value = true;

      controller.clearAllControllers();

      expect(controller.currentPasswordController.text, isEmpty);
      expect(controller.newPasswordController.text, isEmpty);
      expect(controller.confirmPasswordController.text, isEmpty);
      expect(controller.isCurrentPasswordVisible.value, isFalse);
    });
  });
}
