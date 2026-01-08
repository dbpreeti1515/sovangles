import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/report_section/controller/select_location_on_map_controller.dart';

class TestableSelectLocationOnMapController
    extends SelectLocationOnMapController {
  String? toastMsg;
  bool? locationServiceEnabled;
  PermissionStatus? permissionStatus;
  Position? currentPosition;
  List<Placemark>? placemarks;
  LocationPermission? geolocatorPermission;
  CameraUpdate? lastCameraUpdate;

  bool skipInit = true;

  @override
  void onInit() {
    if (!skipInit) super.onInit();
  }

  void manualInit() {
    skipInit = false;
    // We can't call super.onInit() easily because it's already called by GetX if we use Get.put
    // But since we are just instantiating it, we can call it.
    super.onInit();
  }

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
      placemarks ?? [Placemark(street: 'Map St', locality: 'Map City')];

  @override
  Future<LocationPermission> checkGeolocatorPermission() async =>
      geolocatorPermission ?? LocationPermission.always;

  @override
  Future<LocationPermission> requestGeolocatorPermission() async =>
      geolocatorPermission ?? LocationPermission.always;

  @override
  Future<void> animateMapCamera(CameraUpdate update) async {
    lastCameraUpdate = update;
  }
}

void main() {
  group('SelectLocationOnMapController Tests', () {
    late TestableSelectLocationOnMapController controller;

    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial state request permission and gets location', () async {
      controller = TestableSelectLocationOnMapController();
      controller.permissionStatus = PermissionStatus.granted;
      controller.currentPosition = Position(
        latitude: 1.0,
        longitude: 2.0,
        timestamp: DateTime.now(),
        accuracy: 1.0,
        altitude: 1.0,
        heading: 1.0,
        speed: 1.0,
        speedAccuracy: 1.0,
        altitudeAccuracy: 1.0,
        headingAccuracy: 1.0,
      );

      controller.manualInit();

      // Wait for all async ops to finish
      await Future.delayed(const Duration(milliseconds: 100));

      expect(controller.userLocation.value!.latitude, 1.0);
      expect(controller.selectedAddress.value, contains('Map St'));
    });

    test('moveToCurrentLocation updates state', () async {
      controller = TestableSelectLocationOnMapController();
      controller.geolocatorPermission = LocationPermission.always;
      controller.currentPosition = Position(
        latitude: 5.0,
        longitude: 6.0,
        timestamp: DateTime.now(),
        accuracy: 1.0,
        altitude: 1.0,
        heading: 1.0,
        speed: 1.0,
        speedAccuracy: 1.0,
        altitudeAccuracy: 1.0,
        headingAccuracy: 1.0,
      );

      await controller.moveToCurrentLocation();

      expect(controller.userLocation.value!.latitude, 5.0);
      expect(controller.selectedLocation.value!.latitude, 5.0);
    });

    test('confirmLocation returns data when available', () {
      controller = TestableSelectLocationOnMapController();
      controller.selectedLocation.value = LatLng(10, 20);
      controller.selectedAddress.value = 'Test Address';

      final result = controller.confirmLocation();
      expect(result, isNotNull);
      expect(result!.latitude, 10);
      expect(result.name, 'Test Address');
    });

    test('onCameraMove updates selected location', () {
      controller = TestableSelectLocationOnMapController();
      controller.onCameraMove(CameraPosition(target: LatLng(30, 40), zoom: 10));
      expect(controller.selectedLocation.value!.latitude, 30);
    });
  });
}
