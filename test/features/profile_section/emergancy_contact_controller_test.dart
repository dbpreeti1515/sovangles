import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/emergancy_contact_controller.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/models/get_emargency_contact_model.dart';
import 'package:sovangels/features/home_section/models/user_model.dart';
import 'package:phone_form_field/phone_form_field.dart';

class MockProfileRepo extends Fake implements ProfileRepo {
  final Future<Map<String, dynamic>> Function()? mockGetEmergencyContact;
  final Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
  mockAddEmergencyContact;
  final Future<Map<String, dynamic>> Function(String)?
  mockDeleteEmergencyContact;

  MockProfileRepo({
    this.mockGetEmergencyContact,
    this.mockAddEmergencyContact,
    this.mockDeleteEmergencyContact,
  });

  @override
  Future<Map<String, dynamic>> getEmergencyContact() async {
    if (mockGetEmergencyContact != null) return mockGetEmergencyContact!();
    return {'status': false, 'message': 'Mock Not Set'};
  }

  @override
  Future<Map<String, dynamic>> addEmergencyContact(
    Map<String, dynamic> body,
  ) async {
    if (mockAddEmergencyContact != null) return mockAddEmergencyContact!(body);
    return {'status': false, 'message': 'Mock Not Set'};
  }

  @override
  Future<Map<String, dynamic>> deleteEmergencyContact(String id) async {
    if (mockDeleteEmergencyContact != null) {
      return mockDeleteEmergencyContact!(id);
    }
    return {'status': false, 'message': 'Mock Not Set'};
  }
}

class MockCurrentUserController extends Fake implements CurrentUserController {
  @override
  final userModel = Rxn<UserModel>();

  @override
  final RxBool isLoading = false.obs;
}

class TestableEmerancyContactController extends EmerancyContactController {
  TestableEmerancyContactController({
    super.profileRepo,
    super.currentUserController,
  });

  @override
  void showToast(String msg) {}
}

void main() {
  group('EmerancyContactController Tests', () {
    late TestableEmerancyContactController controller;
    late MockProfileRepo mockRepo;
    late MockCurrentUserController mockUserCtrl;

    setUp(() {
      Get.testMode = true;
      mockRepo = MockProfileRepo();
      mockUserCtrl = MockCurrentUserController();
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state is correct', () {
      controller = TestableEmerancyContactController(
        profileRepo: mockRepo,
        currentUserController: mockUserCtrl,
      );
      expect(controller.contacts, isEmpty);
      expect(controller.isLoadingContacts.value, isFalse);
    });

    test('getEmergencyContacts updates contacts on success', () async {
      mockRepo = MockProfileRepo(
        mockGetEmergencyContact: () async => {
          'status': true,
          'message': 'Success',
          'data': [
            {
              '_id': '1',
              'name': 'John Doe',
              'relationship': 'Family',
              'phoneNo': '+1234567890',
            },
          ],
        },
      );

      controller = TestableEmerancyContactController(
        profileRepo: mockRepo,
        currentUserController: mockUserCtrl,
      );

      await controller.getEmergencyContacts();

      expect(controller.contacts.length, 1);
      expect(controller.contacts[0].name, 'John Doe');
    });

    test('addEmergencyContact adds contact and clears form', () async {
      mockRepo = MockProfileRepo(
        mockAddEmergencyContact: (body) async {
          return {
            'status': true,
            'message': 'Contact added',
            'data': {
              '_id': '2',
              'name': body['name'],
              'relationship': body['relationship'],
              'phoneNo': body['phoneNo'],
              'userId': 'user123',
            },
          };
        },
      );

      controller = TestableEmerancyContactController(
        profileRepo: mockRepo,
        currentUserController: mockUserCtrl,
      );

      controller.fullNameController.text = 'jane doe';
      controller.relationshipController.valueSelected.value = 'Parents';
      controller.phoneNumberController.value = const PhoneNumber(
        isoCode: IsoCode.US,
        nsn: '1234567890',
      );

      await controller.addEmergencyContact();

      // Controller capitalizes it to 'Jane doe' OR 'Jane Doe' depending on .capitalizeFirst (Jane doe)
      expect(
        controller.contacts.any((c) => c.name?.toLowerCase() == 'jane doe'),
        isTrue,
      );
      expect(controller.fullNameController.text, isEmpty);
    });

    test('deleteEmergencyContact removes contact', () async {
      mockRepo = MockProfileRepo(
        mockDeleteEmergencyContact: (id) async => {
          'status': true,
          'message': 'Deleted',
        },
      );

      controller = TestableEmerancyContactController(
        profileRepo: mockRepo,
        currentUserController: mockUserCtrl,
      );

      controller.contacts.add(GetEmergencyContactData(sId: '1', name: 'John'));

      await controller.deleteEmergencyContact('1');

      expect(controller.contacts, isEmpty);
    });

    test('clearForm resets controllers', () {
      controller = TestableEmerancyContactController(
        profileRepo: mockRepo,
        currentUserController: mockUserCtrl,
      );

      controller.fullNameController.text = 'Some Name';
      controller.relationshipController.valueSelected.value = 'Parents';

      controller.clearForm();

      expect(controller.fullNameController.text, isEmpty);
      expect(controller.relationshipController.valueSelected.value, isEmpty);
    });
  });
}
