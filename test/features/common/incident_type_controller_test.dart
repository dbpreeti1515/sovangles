import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/common/controllers/incident_type_controller.dart';
import 'package:sovangels/features/common/common_repo/repository.dart';
import 'package:sovangels/features/common/models/incident_type_model.dart';

class MockCommonRepo extends Fake implements CommonRepo {
  final Future<Map<String, dynamic>> Function()? mockGetIncidentTypes;
  MockCommonRepo({this.mockGetIncidentTypes});

  @override
  Future<Map<String, dynamic>> getIncidentTypes() async {
    if (mockGetIncidentTypes != null) return mockGetIncidentTypes!();
    return {'status': true, 'data': []};
  }
}

void main() {
  group('IncidentTypeController Tests', () {
    late IncidentTypeController controller;
    late MockCommonRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('getIncidentTypes updates list on success', () async {
      final mockData = [
        {'_id': '1', 'name': 'Type 1'},
      ];
      mockRepo = MockCommonRepo(
        mockGetIncidentTypes: () async => {'status': true, 'data': mockData},
      );

      controller = IncidentTypeController(repo: mockRepo);
      controller.onInit(); // Call onInit manually

      // Wait for async operations to complete
      await Future.delayed(const Duration(milliseconds: 100));

      expect(controller.incidentTypes.length, 1);
      expect(controller.incidentTypes[0].name, 'Type 1');
    });

    test('getIncidentTypes handles failure', () async {
      mockRepo = MockCommonRepo(
        mockGetIncidentTypes: () async => throw Exception('Fetch failed'),
      );
      controller = IncidentTypeController(repo: mockRepo);
      controller.onInit();

      await Future.delayed(const Duration(milliseconds: 100));

      expect(controller.incidentTypes.isEmpty, isTrue);
      expect(controller.isLoading.value, isFalse);
    });
  });
}
