import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/cms_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function()? mockGetPrivacyPolicy;
  final Future<Map<String, dynamic>> Function()? mockGetTermAndCondition;

  MockProfileRepo({this.mockGetPrivacyPolicy, this.mockGetTermAndCondition});

  @override
  Future<Map<String, dynamic>> getPrivacyPolicy() async {
    if (mockGetPrivacyPolicy != null) return mockGetPrivacyPolicy!();
    return {'status': false};
  }

  @override
  Future<Map<String, dynamic>> getTermAndCondition() async {
    if (mockGetTermAndCondition != null) return mockGetTermAndCondition!();
    return {'status': false};
  }
}

void main() {
  group('CmsController Tests', () {
    late CmsController controller;
    late MockProfileRepo mockRepo;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockProfileRepo();
    });

    tearDown(() {
      Get.reset();
    });

    test('privacyPolicy updates html data on success', () async {
      mockRepo = MockProfileRepo(
        mockGetPrivacyPolicy: () async => {
          'status': true,
          'data': {'content': '<p>Privacy Policy</p>'},
        },
      );

      controller = CmsController(profileRepo: mockRepo);
      await controller.privacyPolicy();

      expect(controller.cmsPrivacyHtmlData.value, '<p>Privacy Policy</p>');
    });

    test('termAndCondition updates html data on success', () async {
      mockRepo = MockProfileRepo(
        mockGetTermAndCondition: () async => {
          'status': true,
          'data': {'content': '<p>Terms</p>'},
        },
      );

      controller = CmsController(profileRepo: mockRepo);
      await controller.termAndCondition();

      expect(controller.cmsTermAndConditionHtmlData.value, '<p>Terms</p>');
    });
  });
}
