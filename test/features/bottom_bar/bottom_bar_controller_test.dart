import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/bottom_bar/controllers/bottom_bar_controller.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';

class MockReportsController extends Fake implements ReportsController {
  bool cleared = false;
  @override
  void clearControllers() {
    cleared = true;
  }
}

class TestableBottomBarController extends BottomBarController {
  bool registered = false;
  MockReportsController? mockReports;

  @override
  bool isReportsControllerRegistered() => registered;

  @override
  ReportsController findReportsController() => mockReports!;
}

void main() {
  group('BottomBarController Tests', () {
    late TestableBottomBarController controller;

    setUp(() {
      Get.testMode = true;
      controller = TestableBottomBarController();
    });

    tearDown(() {
      Get.reset();
    });

    test('changeTab updates index', () {
      controller.changeTab(1);
      expect(controller.currentIndex, 1);
    });

    test('changeTab ignores out of bounds', () {
      controller.changeTab(5);
      expect(controller.currentIndex, 0);
    });

    test('changeTab clears reports controller when leaving tab 3', () {
      controller.changeTab(3);
      expect(controller.currentIndex, 3);

      final mockReports = MockReportsController();
      controller.registered = true;
      controller.mockReports = mockReports;

      controller.changeTab(0);
      expect(controller.currentIndex, 0);
      expect(mockReports.cleared, isTrue);
    });
  });
}
