import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/report_section/controller/select_location_controller.dart';

class MockDio extends Fake implements Dio {
  Future<Response> Function(String)? mockGet;
  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) async {
    if (mockGet != null) {
      final res = await mockGet!(path);
      return res as Response<T>;
    }
    throw UnimplementedError();
  }
}

class TestableSelectLocationController extends SelectLocationController {
  TestableSelectLocationController({super.dio});

  String? toastMsg;
  bool? locationServiceEnabled;
  PermissionStatus? permissionStatus;
  Position? currentPosition;
  List<Placemark>? placemarks;
  bool? settingsOpened;
  String? apiKey;

  @override
  void showToast(String msg) => toastMsg = msg;

  @override
  Future<bool> isLocationServiceEnabled() async =>
      locationServiceEnabled ?? true;

  @override
  Future<PermissionStatus> requestLocationPermissionStatus() async =>
      permissionStatus ?? PermissionStatus.granted;

  @override
  Future<Position> getCurrentPosition() async =>
      currentPosition ??
      Position(
        latitude: 10.0,
        longitude: 20.0,
        timestamp: DateTime.now(),
        accuracy: 1.0,
        altitude: 1.0,
        heading: 1.0,
        speed: 1.0,
        speedAccuracy: 1.0,
        altitudeAccuracy: 1.0,
        headingAccuracy: 1.0,
      );

  @override
  Future<List<Placemark>> getPlacemarks(double lat, double lng) async =>
      placemarks ??
      [Placemark(street: 'Main St', locality: 'City', subLocality: 'Sub')];

  @override
  Future<bool> openSettings() async {
    settingsOpened = true;
    return true;
  }

  @override
  String? getApiKey() => apiKey ?? 'mock_api_key';
}

void main() {
  group('SelectLocationController Tests', () {
    late TestableSelectLocationController controller;
    late MockDio mockDio;

    setUp(() {
      Get.testMode = true;
      mockDio = MockDio();
      controller = TestableSelectLocationController(dio: mockDio);
    });

    tearDown(() {
      Get.reset();
    });

    test('fetchPredictions calls Google Places API and updates list', () async {
      mockDio.mockGet = (path) async {
        return Response(
          requestOptions: RequestOptions(path: path),
          data: {
            'status': 'OK',
            'predictions': [
              {
                'description': 'Test Place',
                'place_id': '123',
                'reference': 'ref123',
                'structured_formatting': {
                  'main_text': 'Test',
                  'secondary_text': 'Place',
                },
                'types': ['geocode'],
              },
            ],
          },
          statusCode: 200,
        );
      };

      await controller.fetchPredictions('test');
      expect(controller.predictions.length, 1);
      expect(controller.predictions[0].description, 'Test Place');
    });

    test('requestLocationPermission handles disabled service', () async {
      controller.locationServiceEnabled = false;
      final result = await controller.requestLocationPermission();
      expect(result, isNull);
      expect(controller.toastMsg, contains('enable location services'));
    });

    test('requestLocationPermission handles granted permission', () async {
      controller.permissionStatus = PermissionStatus.granted;
      controller.currentPosition = Position(
        latitude: 12.34,
        longitude: 56.78,
        timestamp: DateTime.now(),
        accuracy: 1.0,
        altitude: 1.0,
        heading: 1.0,
        speed: 1.0,
        speedAccuracy: 1.0,
        altitudeAccuracy: 1.0,
        headingAccuracy: 1.0,
      );

      controller.placemarks = [
        Placemark(
          street: 'Broadway',
          locality: 'NYC',
          subLocality: 'Manhattan',
        ),
      ];

      final result = await controller.requestLocationPermission();
      expect(result, isNotNull);
      expect(result!.latitude, 12.34);
      expect(result.name, contains('Broadway'));
    });

    test('getPlaceDetails returns LocationData', () async {
      mockDio.mockGet = (path) async {
        return Response(
          requestOptions: RequestOptions(path: path),
          data: {
            'result': {
              'name': 'Great Place',
              'geometry': {
                'location': {'lat': 40.7128, 'lng': -74.0060},
              },
            },
          },
          statusCode: 200,
        );
      };

      final result = await controller.getPlaceDetails('some_id');
      expect(result, isNotNull);
      expect(result!.name, 'Great Place');
      expect(result.latitude, 40.7128);
    });
  });
}
