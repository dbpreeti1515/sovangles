import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

// Mocks
class MockDio extends Fake implements Dio {}

class MockHomeRepo extends Fake implements HomeRepo {}

class TestableMapController extends MapController {
  TestableMapController({super.context, super.dio, super.userRepo});

  PermissionStatus mockPermissionStatus = PermissionStatus.granted;
  Position mockPosition = Position(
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
  List<Placemark> mockPlacemarks = [
    Placemark(
      street: 'Test Street',
      locality: 'Test City',
      subLocality: 'Test SubLocality',
    ),
  ];

  @override
  void showToast(String msg) {}

  @override
  Future<PermissionStatus> requestPermission() async {
    return mockPermissionStatus;
  }

  @override
  Future<Position> getCurrentPosition() async {
    return mockPosition;
  }

  @override
  Future<List<Placemark>> getPlacemarks(double lat, double lng) async {
    return mockPlacemarks;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MapController Tests', () {
    late TestableMapController controller;
    late MockDio mockDio;
    late MockHomeRepo mockRepo;

    setUp(() {
      Get.testMode = true;
      mockDio = MockDio();
      mockRepo = MockHomeRepo();
      controller = TestableMapController(dio: mockDio, userRepo: mockRepo);
    });

    test('Initial state is correct', () {
      expect(controller.userLocation.value, isNull);
      expect(controller.pickupLocation.value, isNull);
      expect(controller.destinationLocation.value, isNull);
      expect(controller.isLoading.value, isFalse);
    });

    test('requestLocationPermission success updates location', () async {
      // Setup mock behavior
      controller.mockPermissionStatus = PermissionStatus.granted;

      await controller.requestLocationPermission();

      expect(controller.userLocation.value, isNotNull);
      expect(controller.userLocation.value!.latitude, equals(22.7196));
      expect(
        controller.pickupLocation.value,
        isNotNull,
      ); // Should ensure pickup default
      expect(controller.pickupController.text, contains('Test Street'));
    });

    test('requestLocationPermission denied does not update location', () async {
      controller.mockPermissionStatus = PermissionStatus.denied;

      await controller.requestLocationPermission();

      expect(controller.userLocation.value, isNull);
    });

    test(
      'getCurrentLocation updates userLocation and pickupLocation',
      () async {
        await controller.refreshLocation();

        expect(controller.userLocation.value, isNotNull);
        expect(controller.userLocation.value?.latitude, 22.7196);
        expect(controller.pickupLocation.value?.latitude, 22.7196);
        expect(controller.pickupController.text, contains('Test SubLocality'));
        expect(controller.locationMarkers.length, greaterThan(0));
      },
    );

    test('setPickupLocation updates state', () {
      final pos = LatLng(10.0, 10.0);
      controller.setPickupLocation(pos);

      expect(controller.pickupLocation.value, equals(pos));
      expect(
        controller.locationMarkers.any(
          (m) => m.markerId.value == 'pickup_location',
        ),
        isTrue,
      );
    });

    test('setDestinationLocation updates state', () {
      final pos = LatLng(20.0, 20.0);
      controller.setDestinationLocation(pos);

      expect(controller.destinationLocation.value, equals(pos));
      expect(
        controller.locationMarkers.any(
          (m) => m.markerId.value == 'destination_location',
        ),
        isTrue,
      );
    });

    test('clearing pickup clears state', () {
      final pos = LatLng(10.0, 10.0);
      controller.setPickupLocation(pos);
      expect(controller.pickupLocation.value, isNotNull);

      controller.clearPickupSelection();
      expect(controller.pickupController.text, isEmpty);
      expect(controller.pickupLocation.value, isNull);
      expect(
        controller.locationMarkers.any(
          (m) => m.markerId.value == 'pickup_location',
        ),
        isFalse,
      );
    });

    test('selectRoute updates distance and duration', () {
      controller.routeDetails['route_0'] = {
        'distance': '5.2 km',
        'duration': '12 mins',
      };
      // We need at least one polyline for selectRoute to succeed without error
      controller.basePolylines['route_0'] = Polyline(
        polylineId: PolylineId('route_0'),
        points: [LatLng(0, 0), LatLng(1, 1)],
      );

      controller.selectRoute('route_0');

      expect(controller.routeDistance.value, '5.2 km');
      expect(controller.routeDuration.value, '12 mins');
    });
  });
}
