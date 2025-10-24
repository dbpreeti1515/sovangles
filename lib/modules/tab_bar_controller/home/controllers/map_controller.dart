import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class MapController extends GetxController {
  // Observable variables
  final Rx<GoogleMapController?> _mapController = Rx<GoogleMapController?>(
    null,
  );
  final Rx<CameraPosition> _initialPosition = Rx<CameraPosition>(
    const CameraPosition(
      target: LatLng(51.5074, -0.1278), // London coordinates
      zoom: 15.0,
    ),
  );
  final Rx<Set<Marker>> _markers = Rx<Set<Marker>>({});
  final RxBool _isLoading = false.obs;
  final RxString _currentLocation = ''.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);

  // Getters
  GoogleMapController? get mapController => _mapController.value;
  CameraPosition get initialPosition => _initialPosition.value;
  Set<Marker> get markers => _markers.value;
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
      Get.snackbar(
        'Permission Required',
        'Location permission is needed to show your current location on the map.',
        snackPosition: SnackPosition.TOP,
      );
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
      _initialPosition.value = CameraPosition(target: latLng, zoom: 15.0);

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
    final marker = Marker(
      markerId: const MarkerId('user_location'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      infoWindow: const InfoWindow(
        title: 'Your Location',
        snippet: 'You are here',
      ),
    );

    _markers.value = {marker};
  }

  // Set map controller
  void setMapController(GoogleMapController controller) {
    _mapController.value = controller;
  }

  // Animate to user location
  Future<void> animateToUserLocation() async {
    if (_userLocation.value != null && _mapController.value != null) {
      await _mapController.value!.animateCamera(
        CameraUpdate.newLatLng(_userLocation.value!),
      );
    }
  }

  // Add emergency marker
  void addEmergencyMarker(LatLng position, String title) {
    final marker = Marker(
      markerId: MarkerId('emergency_${DateTime.now().millisecondsSinceEpoch}'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(title: title, snippet: 'Emergency location'),
    );

    _markers.value = {..._markers.value, marker};
  }

  // Clear all markers except user location
  void clearEmergencyMarkers() {
    _markers.value = _markers.value
        .where((marker) => marker.markerId.value == 'user_location')
        .toSet();
  }

  // Refresh location
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }
}
