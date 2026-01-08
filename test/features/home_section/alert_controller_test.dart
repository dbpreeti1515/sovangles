
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sovangels/features/home_section/controllers/alert_controller.dart';
import 'package:sovangels/features/home_section/models/nearby_alerts_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/utils/constants/enums.dart';

// Fakes
class MockHomeRepo extends Fake implements HomeRepo {
  final Future<Map<String, dynamic>> Function()? mockNearbyAlerts;

  MockHomeRepo({this.mockNearbyAlerts});

  @override
  Future<Map<String, dynamic>> nearbyAlerts() async {
    if (mockNearbyAlerts != null) {
      return mockNearbyAlerts!();
    }
    return {'status': false, 'message': 'Mock Not Set'};
  }
}

class TestableAlertController extends AlertController {
  TestableAlertController({super.homeRepo});

  Position mockPosition = Position(
    longitude: 75.0,
    latitude: 22.0,
    timestamp: DateTime.now(),
    accuracy: 10,
    altitude: 0,
    heading: 0,
    speed: 0,
    speedAccuracy: 0,
    altitudeAccuracy: 0,
    headingAccuracy: 0,
  );

  // Custom mock response for distance
  double mockDistance = 500.0;

  @override
  Future<Position> getCurrentPosition() async {
    return mockPosition;
  }

  @override
  double getDistanceBetween(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return mockDistance;
  }
}

void main() {
  group('AlertController Tests', () {
    late TestableAlertController controller;
    late MockHomeRepo mockRepo;

    setUp(() {
      Get.testMode = true;
    });

    test('fetchNearbyAlerts updates state on success', () async {
      mockRepo = MockHomeRepo(
        mockNearbyAlerts: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {
                'id': '1',
                'fullName': 'User 1',
                'location': {
                  'type': 'Point',
                  'coordinates': [75.0, 22.0],
                  'fullAddress': 'Address',
                },
                'chatRequestStatus': 'pending',
              },
            ],
          };
        },
      );

      controller = TestableAlertController(homeRepo: mockRepo);
      await controller.fetchNearbyAlerts();

      expect(controller.nearbyAlerts.length, 1);
      expect(controller.nearbyAlerts.first.fullName, 'User 1');
      expect(controller.isLoading.value, isFalse);
    });

    test('calculateDistance works correctly', () async {
      controller = TestableAlertController();
      controller.mockPosition = Position(
        longitude: 0,
        latitude: 0,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );

      await controller.getCurrentUserLocation(); // Sets currentUserPosition

      final alert = NearbyAlertUser(
        id: '1',
        fullName: 'Test',
        profileImage: '',
        trustScorePercent: 0,
        status: '',
        sosId: '',
        chatRoomId: '',
        chatRequestStatus: ChatRequestStatus.notRequested,
        location: AlertLocation(
          type: 'Point',
          coordinates: [0.01, 0.01],
          fullAddress: 'Address',
        ),
      );

      // Case 1: < 1000m
      controller.mockDistance = 500;
      expect(controller.calculateDistance(alert), '500 m away');

      // Case 2: > 1000m
      controller.mockDistance = 1500;
      expect(controller.calculateDistance(alert), '1.5 km away');
    });

    test('toggleButtonState updates map', () {
      controller = TestableAlertController();
      expect(controller.isButtonTapped(0), isFalse);

      controller.toggleButtonState(0);
      expect(controller.isButtonTapped(0), isTrue);

      controller.toggleButtonState(0);
      expect(controller.isButtonTapped(0), isFalse);
    });

    test('updateChatRequestStatus updates item', () async {
      mockRepo = MockHomeRepo(
        mockNearbyAlerts: () async {
          return {
            'status': true,
            'message': 'Success',
            'data': [
              {'id': '1', 'chatRequestStatus': 'pending'},
            ],
          };
        },
      );

      controller = TestableAlertController(homeRepo: mockRepo);
      await controller.fetchNearbyAlerts();

      controller.updateChatRequestStatus(
        index: 0,
        status: ChatRequestStatus.active,
      );

      expect(
        controller.nearbyAlerts[0].chatRequestStatus,
        ChatRequestStatus.active,
      );
    });
  });
}
