import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/home_section/models/user_overview_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

// Mock Repo
class MockHomeRepo extends HomeRepo {
  final Future<Map<String, dynamic>> Function()? mockGetUserProfile;
  final Future<Map<String, dynamic>> Function()? mockGetProfileOverview;

  MockHomeRepo({this.mockGetUserProfile, this.mockGetProfileOverview});

  @override
  Future<Map<String, dynamic>> getUserProfile() async {
    if (mockGetUserProfile != null) {
      return mockGetUserProfile!();
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> getProfileOverview() async {
    if (mockGetProfileOverview != null) {
      return mockGetProfileOverview!();
    }
    return {};
  }
}

void main() {
  group('CurrentUserController Tests', () {
    late CurrentUserController controller;
    late MockHomeRepo mockHomeRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('getCurrentUser updates userModel on success', () async {
      mockHomeRepo = MockHomeRepo(
        mockGetUserProfile: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': {
              '_id': '123',
              'fullName': 'John Doe',
              'email': 'john@example.com',
            },
          };
        },
      );

      controller = CurrentUserController(userRepo: mockHomeRepo);
      // Removed manual call since onInit calls it.
      // But we can call it again to be sure or await the onInit if async (onInit is void).
      // Best to call it manually to await completion.

      await controller.getCurrentUser();

      expect(controller.userModel.value, isNotNull);
      expect(controller.userModel.value?.data?.sId, equals('123'));
      expect(controller.userModel.value?.data?.fullName, equals('John Doe'));
    });

    test('getProfileOverview updates userOverviewModel on success', () async {
      mockHomeRepo = MockHomeRepo(
        mockGetProfileOverview: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': {
              '_id': '123',
              'fullName': 'John Doe',
              'identityVerification': {'status': 'approved'},
            },
          };
        },
      );

      controller = CurrentUserController(userRepo: mockHomeRepo);
      await controller.getProfileOverview();

      expect(controller.userOverviewModel.value, isNotNull);
      expect(
        controller.userOverviewModel.value?.identityVerification?.status,
        equals('approved'),
      );
      expect(controller.identityVerified, isTrue);
      expect(
        controller.getIdentityVerificationStatusText(),
        equals('Verified'),
      );
    });

    test('identity verification status text formatting', () async {
      controller = CurrentUserController();

      // Manually set model to test helpers
      controller.userOverviewModel.value = UserOverviewData(
        identityVerification: IdentityVerification(
          status: 'resubmission_required',
        ),
      );
      expect(
        controller.getIdentityVerificationStatusText(),
        equals('Resubmission Required'),
      );

      controller.userOverviewModel.value = UserOverviewData(
        identityVerification: IdentityVerification(status: 'pending'),
      );
      expect(controller.getIdentityVerificationStatusText(), equals('Pending'));

      controller.userOverviewModel.value = null; // Reset
      expect(
        controller.getIdentityVerificationStatusText(),
        equals('Not Verified'),
      );
    });
  });
}
