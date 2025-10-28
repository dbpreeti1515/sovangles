import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class MapController extends GetxController {
  // Observable variables
  final Rx<flutter_map.MapController?> _flutterMapController =
      Rx<flutter_map.MapController?>(null);
  final Rx<LatLng> _initialPosition = Rx<LatLng>(
    const LatLng(51.5074, -0.1278), // London coordinates
  );
  final RxDouble _zoom = 15.0.obs;
  final RxList<flutter_map.Marker> _markers = RxList<flutter_map.Marker>([]);
  final RxBool _isLoading = false.obs;
  final RxString _currentLocation = ''.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);

  // Getters
  flutter_map.MapController? get mapController => _flutterMapController.value;
  LatLng get initialPosition => _initialPosition.value;
  double get zoom => _zoom.value;
  List<flutter_map.Marker> get markers => _markers;
  bool get isLoading => _isLoading.value;
  String get currentLocation => _currentLocation.value;
  LatLng? get userLocation => _userLocation.value;

  @override
  void onInit() {
    super.onInit();
    _requestLocationPermission();
  }

  // Request location permission
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      // Get.snackbar(
      //   'Permission Required',
      //   'Location permission is needed to show your current location on the map.',
      //   snackPosition: SnackPosition.TOP,
      // );
    }
  }

  // Get current location
  Future<void> _getCurrentLocation() async {
    try {
      _isLoading.value = true;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);
      _userLocation.value = latLng;

      // Update camera position to user location
      _initialPosition.value = latLng;
      _zoom.value = 15.0;

      // Add user location marker
      _addUserLocationMarker(latLng);

      // Set location text
      _currentLocation.value =
          'Lat: ${latLng.latitude.toStringAsFixed(4)}, Lng: ${latLng.longitude.toStringAsFixed(4)}';
    } catch (e) {
      Get.snackbar(
        'Location Error',
        'Unable to get current location: $e',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Add user location marker
  void _addUserLocationMarker(LatLng position) {
    final marker = flutter_map.Marker(
      point: position,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: const Icon(Icons.location_on, color: Colors.white, size: 20),
      ),
    );

    _markers.clear();
    _markers.add(marker);
  }

  // Set map controller
  void setMapController(flutter_map.MapController controller) {
    _flutterMapController.value = controller;
  }

  // Animate to user location
  Future<void> animateToUserLocation() async {
    if (_userLocation.value != null && _flutterMapController.value != null) {
      _flutterMapController.value!.move(_userLocation.value!, _zoom.value);
    }
  }

  // Add emergency marker
  void addEmergencyMarker(LatLng position, String title) {
    final marker = flutter_map.Marker(
      point: position,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: const Icon(Icons.warning, color: Colors.white, size: 20),
      ),
    );

    _markers.add(marker);
  }

  // Clear all markers except user location
  void clearEmergencyMarkers() {
    _markers.removeWhere(
      (marker) =>
          marker.child is! Container ||
          (marker.child as Container).child is! Icon ||
          ((marker.child as Container).child as Icon?)?.icon !=
              Icons.location_on,
    );
  }

  // Refresh location
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }
}
