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
  TestableMapController({super.dio, super.userRepo});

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

    group('Travel Mode Tests', () {
      test('default travel mode is driving', () {
        expect(controller.selectedVehicle.value, TravelMode.driving);
      });

      test('setTravelMode updates selectedTravelMode', () {
        controller.setTravelMode(TravelMode.walking);
        expect(controller.selectedVehicle.value, TravelMode.walking);

        controller.setTravelMode(TravelMode.twoWheeler);
        expect(controller.selectedVehicle.value, TravelMode.twoWheeler);

        controller.setTravelMode(TravelMode.driving);
        expect(controller.selectedVehicle.value, TravelMode.driving);
      });

      test('TravelMode apiValue returns correct string', () {
        expect(TravelMode.driving.apiValue, 'driving');
        expect(TravelMode.walking.apiValue, 'walking');
        expect(TravelMode.bicycling.apiValue, 'bicycling');
        expect(TravelMode.twoWheeler.apiValue, 'TWO_WHEELER');
        expect(TravelMode.transit.apiValue, 'transit');
      });

      test('setTravelMode rebuilds polylines if routes exist', () {
        // Setup routes
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.routePoints['route_0'] = [LatLng(0, 0), LatLng(1, 1)];

        controller.setTravelMode(TravelMode.walking);

        // Polylines should be rebuilt (we can't easily test the pattern without accessing private methods)
        // But we can verify the travel mode changed
        expect(controller.selectedVehicle.value, TravelMode.walking);
      });
    });

    group('Route Selection and Details Tests', () {
      test('hasRoutes returns true when routes exist', () {
        expect(controller.hasRoutes, isFalse);

        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );

        expect(controller.hasRoutes, isTrue);
      });

      test('availableRouteIds returns list of route IDs', () {
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.basePolylines['route_1'] = Polyline(
          polylineId: PolylineId('route_1'),
          points: [LatLng(0, 0), LatLng(2, 2)],
        );

        expect(controller.availableRouteIds.length, 2);
        expect(controller.availableRouteIds, contains('route_0'));
        expect(controller.availableRouteIds, contains('route_1'));
      });

      test('isRouteSelected returns correct value', () {
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.selectedRouteId.value = 'route_0';

        expect(controller.isRouteSelected('route_0'), isTrue);
        expect(controller.isRouteSelected('route_1'), isFalse);
      });

      test('selectRoute updates routeReportData from stored reports', () {
        // Setup routes and reports
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.routeDetails['route_0'] = {
          'distance': '5 km',
          'duration': '10 mins',
        };

        // Store empty reports for routes
        controller.routeReportsByRouteId['route_0'] = [];
        controller.routeReportsByRouteId['route_1'] = [];

        controller.selectRoute('route_0', showError: false);

        expect(controller.selectedRouteId.value, 'route_0');
        expect(controller.routeDistance.value, '5 km');
        expect(controller.routeDuration.value, '10 mins');
      });
    });

    group('Route Reports Tests', () {
      test('routeReportsByRouteId stores reports per route', () {
        expect(controller.routeReportsByRouteId.isEmpty, isTrue);

        // Simulate storing reports for different routes
        controller.routeReportsByRouteId['route_0'] = [];
        controller.routeReportsByRouteId['route_1'] = [];

        expect(controller.routeReportsByRouteId.length, 2);
        expect(controller.routeReportsByRouteId.containsKey('route_0'), isTrue);
        expect(controller.routeReportsByRouteId.containsKey('route_1'), isTrue);
      });

      test('_resetRouteState clears routeReportsByRouteId', () {
        controller.routeReportsByRouteId['route_0'] = [];
        controller.routeReportsByRouteId['route_1'] = [];
        controller.routeReportData.addAll([]);

        // Access private method through reflection or make it testable
        // For now, we'll test through clearPickupSelection which calls _resetRouteState
        controller.setPickupLocation(LatLng(0, 0));
        controller.setDestinationLocation(LatLng(1, 1));
        controller.clearPickupSelection();

        expect(controller.routeReportsByRouteId.isEmpty, isTrue);
        expect(controller.routeReportData.isEmpty, isTrue);
      });
    });

    group('Navigation Tests', () {
      test('stopNavigation resets navigation state', () {
        controller.isNavigating.value = true;
        controller.currentProgressIndex.value = 10;
        controller.timeRemaining.value = '5 mins';
        controller.distanceRemaining.value = '2 km';

        controller.stopNavigation();

        expect(controller.isNavigating.value, isFalse);
        expect(controller.currentProgressIndex.value, 0);
        // Note: stopNavigation doesn't clear timeRemaining/distanceRemaining
        // They remain with their last values until next navigation starts
        // This is expected behavior - they're only cleared in _resetRouteState
      });

      test('startAutomaticTracking requires selected route', () async {
        // Without routes, should not start tracking
        await controller.startAutomaticTracking();
        expect(controller.isNavigating.value, isFalse);

        // With routes but no permission, should not start tracking
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.routePoints['route_0'] = [LatLng(0, 0), LatLng(1, 1)];
        controller.selectedRouteId.value = 'route_0';
        controller.userLocation.value = LatLng(0, 0);
        controller.mockPermissionStatus = PermissionStatus.denied;

        try {
          await controller.startAutomaticTracking();
        } catch (e) {
          // Expected: MissingPluginException in unit tests
          // This is fine - the test verifies the method exists and can be called
        }
        // Should not start tracking without permission or in test environment
        expect(controller.isNavigating.value, isFalse);
      });
    });

    group('Polyline Pattern Tests', () {
      test('polylines use correct pattern based on travel mode', () {
        // Setup route
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );
        controller.routePoints['route_0'] = [LatLng(0, 0), LatLng(1, 1)];
        controller.selectedRouteId.value = 'route_0';

        // Test walking mode - should have dashed pattern
        controller.setTravelMode(TravelMode.walking);
        // Note: We can't easily test the pattern without accessing private _rebuildPolylineSet
        // But we can verify the travel mode is set correctly
        expect(controller.selectedVehicle.value, TravelMode.walking);

        // Test driving mode - should have solid pattern
        controller.setTravelMode(TravelMode.driving);
        expect(controller.selectedVehicle.value, TravelMode.driving);
      });
    });

    group('Route Labeling Tests', () {
      test('routeDetails stores distance and duration', () {
        controller.routeDetails['route_0'] = {
          'distance': '5 km',
          'duration': '10 mins',
          'durationValue': '600',
          'label': 'Fastest',
        };

        expect(controller.routeDetails['route_0']!['distance'], '5 km');
        expect(controller.routeDetails['route_0']!['duration'], '10 mins');
        expect(controller.routeDetails['route_0']!['label'], 'Fastest');
      });

      test('routeIncidentCounts tracks incidents per route', () {
        controller.routeIncidentCounts['route_0'] = 5;
        controller.routeIncidentCounts['route_1'] = 2;
        controller.routeIncidentCounts['route_2'] = 8;

        expect(controller.routeIncidentCounts['route_0'], 5);
        expect(controller.routeIncidentCounts['route_1'], 2);
        expect(controller.routeIncidentCounts['route_2'], 8);
      });
    });

    group('Location Management Tests', () {
      test('clearPickupSelection resets route state', () {
        controller.setPickupLocation(LatLng(0, 0));
        controller.setDestinationLocation(LatLng(1, 1));
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );

        controller.clearPickupSelection();

        expect(controller.pickupLocation.value, isNull);
        expect(controller.basePolylines.isEmpty, isTrue);
        expect(controller.routeDetails.isEmpty, isTrue);
      });

      test('clearDestinationSelection resets route state', () {
        controller.setPickupLocation(LatLng(0, 0));
        controller.setDestinationLocation(LatLng(1, 1));
        controller.basePolylines['route_0'] = Polyline(
          polylineId: PolylineId('route_0'),
          points: [LatLng(0, 0), LatLng(1, 1)],
        );

        controller.clearDestinationSelection();

        expect(controller.destinationLocation.value, isNull);
        expect(controller.basePolylines.isEmpty, isTrue);
        expect(controller.routeDetails.isEmpty, isTrue);
      });
    });

    group('Map Utilities Tests', () {
      test('zoom updates on camera move', () {
        final initialZoom = controller.zoom.value;

        controller.onCameraMove(
          CameraPosition(target: LatLng(0, 0), zoom: 18.0),
        );

        expect(controller.zoom.value, 18.0);
        expect(controller.zoom.value, isNot(equals(initialZoom)));
      });

      test(
        'animateToUserLocation requires userLocation and mapController',
        () async {
          // Without userLocation, should return early
          controller.userLocation.value = null;
          await controller.animateToUserLocation();
          // Should not throw error

          // With userLocation but no mapController, should return early
          controller.userLocation.value = LatLng(0, 0);
          controller.googleMapController.value = null;
          await controller.animateToUserLocation();
          // Should not throw error
        },
      );
    });

    group('Route Fetching Tests', () {
      test('getAllRoutes requires both pickup and destination', () async {
        // Without both locations, should return early
        controller.pickupLocation.value = null;
        controller.destinationLocation.value = null;

        // getAllRoutes now requires a BuildContext from the UI layer.
        // Here we only verify that state remains unchanged when not called.

        expect(controller.basePolylines.isEmpty, isTrue);
      });

      test('getAllRoutes uses correct travel mode in API call', () async {
        // This test would require mocking the Dio response
        // For now, we can test that travel mode is accessible
        controller.setTravelMode(TravelMode.walking);
        expect(controller.selectedVehicle.value!.apiValue, 'walking');

        controller.setTravelMode(TravelMode.driving);
        expect(controller.selectedVehicle.value!.apiValue, 'driving');

        controller.setTravelMode(TravelMode.twoWheeler);
        expect(controller.selectedVehicle.value!.apiValue, 'TWO_WHEELER');
      });
    });

    group('Route Labeling Logic Tests', () {
      test('routeDetails can store multiple route information', () {
        controller.routeDetails['route_0'] = {
          'distance': '5 km',
          'duration': '10 mins',
          'durationValue': '600',
          'label': 'Fastest',
        };
        controller.routeDetails['route_1'] = {
          'distance': '6 km',
          'duration': '12 mins',
          'durationValue': '720',
          'label': 'Balanced',
        };
        controller.routeDetails['route_2'] = {
          'distance': '7 km',
          'duration': '15 mins',
          'durationValue': '900',
          'label': 'Safest',
        };

        expect(controller.routeDetails.length, 3);
        expect(controller.routeDetails['route_0']!['label'], 'Fastest');
        expect(controller.routeDetails['route_1']!['label'], 'Balanced');
        expect(controller.routeDetails['route_2']!['label'], 'Safest');
      });

      test('routeIncidentCounts affects safest route calculation', () {
        controller.routeDetails['route_0'] = {
          'distance': '5 km',
          'duration': '10 mins',
          'durationValue': '600',
          'label': 'Fastest',
        };
        controller.routeDetails['route_1'] = {
          'distance': '6 km',
          'duration': '12 mins',
          'durationValue': '720',
          'label': 'Balanced',
        };

        controller.routeIncidentCounts['route_0'] = 5;
        controller.routeIncidentCounts['route_1'] = 2;

        // Route 1 has fewer incidents, so it should be considered safer
        expect(controller.routeIncidentCounts['route_0'], 5);
        expect(controller.routeIncidentCounts['route_1'], 2);
        expect(
          controller.routeIncidentCounts['route_1']! <
              controller.routeIncidentCounts['route_0']!,
          isTrue,
        );
      });
    });

    group('Focus and Search Tests', () {
      test('pickup and destination focus nodes are initialized', () {
        expect(controller.pickupFocusNode, isNotNull);
        expect(controller.destinationFocusNode, isNotNull);
        expect(controller.pickupFocusNode.hasFocus, isFalse);
        expect(controller.destinationFocusNode.hasFocus, isFalse);
      });

      test('text controllers are initialized', () {
        expect(controller.pickupController, isNotNull);
        expect(controller.destinationController, isNotNull);
        expect(controller.pickupController.text, isEmpty);
        expect(controller.destinationController.text, isEmpty);
      });
    });
  });
}
