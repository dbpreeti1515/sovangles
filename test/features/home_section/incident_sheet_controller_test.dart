import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/home_section/models/route_report_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

// Mocks
class MockHomeRepo extends HomeRepo {
  final Future<Map<String, dynamic>> Function(String reportId, String reaction)?
  mockReportSupport;

  MockHomeRepo({this.mockReportSupport});

  @override
  Future<Map<String, dynamic>> reportSupport(
    String reportId,
    String reaction,
  ) async {
    if (mockReportSupport != null) {
      return mockReportSupport!(reportId, reaction);
    }
    return {'status': true, 'message': 'Success'};
  }
}

class TestableIncidentSheetController extends IncidentSheetController {
  TestableIncidentSheetController({super.homeRepo});

  @override
  void showToast(String msg) {}
}

void main() {
  group('IncidentSheetController Tests', () {
    late TestableIncidentSheetController controller;
    late MockHomeRepo mockHomeRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('Initial state is correct', () {
      controller = TestableIncidentSheetController();
      expect(controller.incidents, isEmpty);
      expect(controller.supportStatusById, isEmpty);
      expect(controller.liking, isEmpty);
      expect(controller.disliking, isEmpty);
    });

    test('updateRouteReportIncidents updates incidents and init status', () {
      controller = TestableIncidentSheetController();
      final incident = RouteReportData(sId: '1', supportStatus: 'like');

      controller.updateRouteReportIncidents([incident]);

      expect(controller.incidents.length, 1);
      expect(controller.supportStatusById['1'], equals('like'));
    });

    test('toggleLike updates status and calls repo', () async {
      bool repoCalled = false;
      mockHomeRepo = MockHomeRepo(
        mockReportSupport: (id, reaction) async {
          repoCalled = true;
          expect(id, equals('1'));
          expect(reaction, equals('like'));
          return {'status': true};
        },
      );

      controller = TestableIncidentSheetController(homeRepo: mockHomeRepo);
      final incident = RouteReportData(sId: '1', supportStatus: null);
      controller.updateRouteReportIncidents([incident]);

      // Action
      await controller.toggleLike(incident);

      // Assert
      expect(repoCalled, isTrue);
      // Since it toggles, if it was null, it becomes 'like'.
      expect(controller.supportStatusById['1'], equals('like'));
    });

    test('toggleLike reverts on failure', () async {
      mockHomeRepo = MockHomeRepo(
        mockReportSupport: (id, reaction) async {
          return {'status': false, 'message': 'Fail'};
        },
      );

      controller = TestableIncidentSheetController(homeRepo: mockHomeRepo);
      final incident = RouteReportData(sId: '1', supportStatus: null);
      controller.updateRouteReportIncidents([incident]);

      // Action
      await controller.toggleLike(incident);

      // Assert: Should revert to previous (null)
      expect(controller.supportStatusById['1'], isNull);
    });

    test('toggleDislike updates status and calls repo', () async {
      bool repoCalled = false;
      mockHomeRepo = MockHomeRepo(
        mockReportSupport: (id, reaction) async {
          repoCalled = true;
          expect(id, equals('1'));
          expect(reaction, equals('dislike'));
          return {'status': true};
        },
      );

      controller = TestableIncidentSheetController(homeRepo: mockHomeRepo);
      final incident = RouteReportData(sId: '1', supportStatus: null);
      controller.updateRouteReportIncidents([incident]);

      // Action
      await controller.toggleDislike(incident);

      // Assert
      expect(repoCalled, isTrue);
      expect(controller.supportStatusById['1'], equals('dislike'));
    });
  });
}
