import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:sovangels/features/home_section/controllers/home_controller.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/data/notificationSection/notification_service.dart';

// Mocks
class MockHomeRepo extends HomeRepo {
  final Future<Map<String, dynamic>> Function(Map<String, dynamic> body)?
  mockUpdateUserCurrentLocation;
  final Future<Map<String, dynamic>> Function()? mockGetReportNearby;
  final Future<Map<String, dynamic>> Function(List<String> ids)?
  mockGetReportDetails;

  MockHomeRepo({
    this.mockUpdateUserCurrentLocation,
    this.mockGetReportNearby,
    this.mockGetReportDetails,
  });

  @override
  Future<Map<String, dynamic>> updateUserCurrentLocation(
    Map<String, dynamic> body,
  ) async {
    if (mockUpdateUserCurrentLocation != null) {
      return mockUpdateUserCurrentLocation!(body);
    }
    return {'status': true, 'data': 'Updated'};
  }

  @override
  Future<Map<String, dynamic>> getReportNearby() async {
    if (mockGetReportNearby != null) {
      return mockGetReportNearby!();
    }
    return {'status': true, 'data': []};
  }

  @override
  Future<Map<String, dynamic>> getReportDetails(List<String> ids) async {
    if (mockGetReportDetails != null) {
      return mockGetReportDetails!(ids);
    }
    return {'status': true, 'data': []};
  }
}

class MockNotificationService extends Fake implements NotificationService {
  @override
  Future<void> initialize() async {}
}

class TestableHomeController extends HomeScreenController {
  TestableHomeController({super.notificationService, super.userRepo});

  @override
  void showToast(String msg) {}

  @override
  void showLoader(BuildContext context) {}

  @override
  void hideLoader(BuildContext context) {}

  @override
  void showBottomSheet(BuildContext context, List<ReportDetailData> data) {}

  @override
  Future<BitmapDescriptor> getAssetBitmapDescriptor(String assetName) async {
    return BitmapDescriptor.defaultMarker;
  }

  @override
  BitmapDescriptor getDefaultMarkerWithHue(double hue) {
    return BitmapDescriptor.defaultMarker;
  }

  @override
  Future<Position> getCurrentPosition() async {
    return Position(
      longitude: 75.8577,
      latitude: 22.7196,
      timestamp: DateTime.now(),
      accuracy: 10,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
  }

  @override
  Future<List<Placemark>> getPlacemarks(double lat, double lng) async {
    return [
      Placemark(
        street: 'Test Street',
        locality: 'Test City',
        country: 'Test Country',
      ),
    ];
  }
}

class FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeController Tests', () {
    late TestableHomeController controller;
    late MockHomeRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('Initial state is correct', () {
      controller = TestableHomeController(
        notificationService: MockNotificationService(),
      );
      expect(controller.userLocation.value, isNotNull); // Defaults to Indore
      expect(controller.isLoading.value, isFalse);
    });

    test('getReportNearby updates heatmapPoints', () async {
      mockRepo = MockHomeRepo(
        mockGetReportNearby: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {
                '_id': 'grid1',
                'lat': 22.7,
                'lng': 75.8,
                'gridColor': 'DC2626',
                'reports': ['r1', 'r2'],
              },
            ],
          };
        },
      );

      controller = TestableHomeController(
        userRepo: mockRepo,
        notificationService: MockNotificationService(),
      );
      await controller.getReportNearby();

      expect(controller.heatmapPoints.length, 1);
      expect(controller.heatmapPoints.first.id, equals('grid1'));
      expect(controller.heatmapPoints.first.gridColor, equals('DC2626'));
    });

    test('updateUserCurrentLocation calls repo with address', () async {
      bool called = false;
      mockRepo = MockHomeRepo(
        mockUpdateUserCurrentLocation: (body) async {
          called = true;
          // Verify address format from TestableHomeController.getPlacemarks
          expect(body['fullAddress'], contains('Test Street'));
          expect(body['latitude'], equals(22.7196));
          return {'status': true, 'data': 'Updated'};
        },
      );

      controller = TestableHomeController(
        userRepo: mockRepo,
        notificationService: MockNotificationService(),
      );
      // Manually trigger server update logic since internal _getCurrentLocation triggers it
      // But we can test it directly if we set location first
      controller.userLocation.value = LatLng(22.7196, 75.8577);

      await controller.updateUserCurrentLocation(LatLng(22.7196, 75.8577));
      expect(called, isTrue);
    });

    test('helpers: getAllReportingIds and getReportingIdsForGrid', () async {
      mockRepo = MockHomeRepo(
        mockGetReportNearby: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {
                '_id': 'grid1',
                'lat': 22.7,
                'lng': 75.8,
                'gridColor': 'DC2626',
                'reports': ['r1', 'r2'],
              },
              {
                '_id': 'grid2',
                'lat': 22.8,
                'lng': 75.9,
                'gridColor': 'FFD700',
                'reports': ['r3'],
              },
            ],
          };
        },
      );

      controller = TestableHomeController(
        userRepo: mockRepo,
        notificationService: MockNotificationService(),
      );
      await controller.getReportNearby(); // Populate model

      final allIds = controller.getAllReportingIds();
      expect(allIds, containsAll(['r1', 'r2', 'r3']));
      expect(allIds.length, 3);

      final grid1Ids = controller.getReportingIdsForGrid('grid1');
      expect(grid1Ids, containsAll(['r1', 'r2']));

      final emptyIds = controller.getReportingIdsForGrid('invalid');
      expect(emptyIds, isEmpty);
    });

    test('addHeatmapMarkers creates markers', () {
      controller = TestableHomeController(
        notificationService: MockNotificationService(),
      );
      controller.heatmapPoints.add(
        HeatmapPoint(
          id: 'h1',
          position: LatLng(22.0, 75.0),
          gridColor: 'DC2626',
          reportIds: ['r1'],
        ),
      );

      controller.addHeatmapMarkers(FakeContext());
      expect(controller.markers.length, 1);
      expect(controller.markers.first.markerId.value, equals('h1'));
    });
  });
}
