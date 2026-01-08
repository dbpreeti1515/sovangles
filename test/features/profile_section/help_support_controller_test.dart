import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/help_support_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:flutter/material.dart';

class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
  mockHelpAndSupport;

  MockProfileRepo({this.mockHelpAndSupport});

  @override
  Future<Map<String, dynamic>> helpAndSupport(Map<String, dynamic> body) async {
    if (mockHelpAndSupport != null) return mockHelpAndSupport!(body);
    return {'status': false};
  }
}

class TestableHelpSupportController extends HelpSupportController {
  TestableHelpSupportController({super.profileRepo});

  bool successDialogOpen = false;
  String? toastMsg;

  @override
  void showToast(String msg) => toastMsg = msg;

  @override
  void showSuccessDialog(BuildContext context, VoidCallback onTap) {
    successDialogOpen = true;
  }
}

void main() {
  group('HelpSupportController Tests', () {
    late TestableHelpSupportController controller;
    late MockProfileRepo mockRepo;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockProfileRepo();
    });

    tearDown(() {
      Get.reset();
    });

    test('submitQuery shows success dialog on success', () async {
      mockRepo = MockProfileRepo(
        mockHelpAndSupport: (body) async => {
          'status': true,
          'message': 'Success',
        },
      );

      controller = TestableHelpSupportController(profileRepo: mockRepo);
      controller.messegeController.text = 'Need help';

      await controller.submitQuery(MockBuildContext());

      expect(controller.successDialogOpen, isTrue);
      expect(controller.isSubmitting.value, isFalse);
    });

    test('submitQuery shows toast on failure', () async {
      mockRepo = MockProfileRepo(
        mockHelpAndSupport: (body) async => {
          'status': false,
          'message': 'Failed',
        },
      );

      controller = TestableHelpSupportController(profileRepo: mockRepo);

      await controller.submitQuery(MockBuildContext());

      expect(controller.toastMsg, 'Failed');
      expect(controller.successDialogOpen, isFalse);
    });
  });
}

class MockBuildContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}
