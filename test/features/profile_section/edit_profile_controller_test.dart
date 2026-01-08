import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';

// Fakes
class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
  mockUpdateProfile;

  MockProfileRepo({this.mockUpdateProfile});

  @override
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async {
    if (mockUpdateProfile != null) {
      return mockUpdateProfile!(body);
    }
    return {'status': false, 'message': 'Mock Not Set'};
  }
}

void main() {
  group('EditProfileController Tests', () {
    late MockProfileRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('MockProfileRepo can be created with custom behavior', () {
      mockRepo = MockProfileRepo(
        mockUpdateProfile: (body) async {
          return {'status': true, 'message': 'Success'};
        },
      );

      expect(mockRepo, isNotNull);
    });

    test('MockProfileRepo returns mock data correctly', () async {
      mockRepo = MockProfileRepo(
        mockUpdateProfile: (body) async {
          return {
            'status': true,
            'message': 'Profile updated',
            'data': {'fullName': body['fullName']},
          };
        },
      );

      final result = await mockRepo.updateProfile({'fullName': 'Test User'});
      expect(result['status'], isTrue);
      expect(result['data']['fullName'], 'Test User');
    });
  });
}
