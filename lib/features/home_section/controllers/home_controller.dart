import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class HomeScreenController extends GetxController {
  // ------------------- Google Map controller -----------------

  final Rx<GoogleMapController?> _googleMapController =
      Rx<GoogleMapController?>(null);

  // ------------------- Text editing controllers -----------------
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();

  // ------------------- Observable states -----------------
  Rx<LatLng?> pickupLocation = Rx<LatLng?>(null);
  Rx<LatLng?> destinationLocation = Rx<LatLng?>(null);
  final Rx<LatLng> _initialPosition = const LatLng(
    51.5074,
    -0.1278,
  ).obs; // Default London
  final RxDouble _zoom = 13.0.obs;

  //---------------------------- for add a location of risks in a map ----------------------------------
  final RxSet<Marker> _markers = <Marker>{}.obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentLocation = ''.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final RxBool isSearchLocation = false.obs;

  // ------------------- Getters -----------------
  GoogleMapController? get mapController => _googleMapController.value;
  LatLng get initialPosition => _initialPosition.value;
  double get zoom => _zoom.value;
  Set<Marker> get markers => _markers;
  bool get isLoading => _isLoading.value;
  String get currentLocation => _currentLocation.value;
  LatLng? get userLocation => _userLocation.value;

  // ------------------- Initialization -----------------
  @override
  void onInit() {
    super.onInit();
    _requestLocationPermission();
  }

  // ------------------- Request location permission -----------------
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      Get.snackbar(
        'Permission Denied',
        'Location permission is required to show your position.',
      );
    }
  }

  // ------------------- Get current location -----------------
  Future<void> _getCurrentLocation() async {
    try {
      _isLoading.value = true;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latLng = LatLng(position.latitude, position.longitude);
      _userLocation.value = latLng;
      _initialPosition.value = latLng;
      _currentLocation.value =
          'Lat: ${latLng.latitude.toStringAsFixed(4)}, Lng: ${latLng.longitude.toStringAsFixed(4)}';

      _addUserLocationMarker(latLng);
      await animateToUserLocation();
    } catch (e, stackTrace) {
      print("Error: $e");
      print("StackTrace: $stackTrace");
    } finally {
      _isLoading.value = false;
    }
  }

  // ------------------- Add user location marker -----------------
  void _addUserLocationMarker(LatLng position) {
    final marker = Marker(
      markerId: const MarkerId('user_location'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      infoWindow: const InfoWindow(title: 'You are here'),
    );

    _markers.clear();
    _markers.add(marker);
  }

  // ------------------- Set map controller -----------------
  void setMapController(GoogleMapController controller) {
    _googleMapController.value = controller;
  }

  // ------------------- Animate to user location -----------------
  Future<void> animateToUserLocation() async {
    if (_userLocation.value != null && _googleMapController.value != null) {
      await _googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _userLocation.value!, zoom: _zoom.value),
        ),
      );
    }
  }

  // ------------------- Add emergency marker -----------------
  void addEmergencyMarker(LatLng position, String title) {
    final marker = Marker(
      markerId: MarkerId(
        'emergency_${position.latitude}_${position.longitude}',
      ),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(title: title),
    );
    _markers.add(marker);
  }

  // ------------------- Clear emergency markers -----------------
  void clearEmergencyMarkers() {
    _markers.removeWhere((m) => m.markerId.value.startsWith('emergency_'));
  }

  // ------------------- Refresh location -----------------
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }

  // ------------------- Set pickup location -----------------

  void setPickupLocation(LatLng pos) {
    pickupLocation.value = pos;
    _addMarker(pos, "Pickup", BitmapDescriptor.hueBlue);
  }

  void setDestinationLocation(LatLng pos) {
    destinationLocation.value = pos;
    _addMarker(pos, "Destination", BitmapDescriptor.hueRed);
  }

  void _addMarker(LatLng position, String id, double hue) {
    markers.add(
      Marker(
        markerId: MarkerId(id),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(title: id),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_map/flutter_map.dart' as flutter_map;
// import 'package:geolocator/geolocator.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:permission_handler/permission_handler.dart';

// class HomeScreenController extends GetxController {
//   // Observable variables
//   final Rx<flutter_map.MapController?> _flutterMapController =
//       Rx<flutter_map.MapController?>(null);
//   final Rx<LatLng> _initialPosition = Rx<LatLng>(
//     const LatLng(51.5074, -0.1278),
//   );
//   final RxDouble _zoom = 15.0.obs;
//   final RxList<flutter_map.Marker> _markers = RxList<flutter_map.Marker>([]);
//   final RxBool _isLoading = false.obs;
//   final RxString _currentLocation = ''.obs;
//   final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);

//   final RxBool isSearchLocation = false.obs;

//   // Getters
//   flutter_map.MapController? get mapController => _flutterMapController.value;
//   LatLng get initialPosition => _initialPosition.value;
//   double get zoom => _zoom.value;
//   List<flutter_map.Marker> get markers => _markers;
//   bool get isLoading => _isLoading.value;
//   String get currentLocation => _currentLocation.value;
//   LatLng? get userLocation => _userLocation.value;

//   @override
//   void onInit() {
//     super.onInit();
//     _requestLocationPermission();
//   }

//   // Request location permission
//   Future<void> _requestLocationPermission() async {
//     final status = await Permission.location.request();
//     if (status.isGranted) {
//       _getCurrentLocation();
//     } else {}
//   }

//   // Get current location
//   Future<void> _getCurrentLocation() async {
//     try {
//       _isLoading.value = true;

//       final position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );

//       final latLng = LatLng(position.latitude, position.longitude);
//       _userLocation.value = latLng;

//       // Update camera position to user location
//       _initialPosition.value = latLng;
//       _zoom.value = 15.0;

//       // Add user location marker
//       _addUserLocationMarker(latLng);

//       // Set location text
//       _currentLocation.value =
//           'Lat: ${latLng.latitude.toStringAsFixed(4)}, Lng: ${latLng.longitude.toStringAsFixed(4)}';
//     } catch (e) {
//       Get.snackbar(
//         'Location Error',
//         'Unable to get current location: $e',
//         snackPosition: SnackPosition.TOP,
//       );
//     } finally {
//       _isLoading.value = false;
//     }
//   }

//   // Add user location marker
//   void _addUserLocationMarker(LatLng position) {
//     final marker = flutter_map.Marker(
//       point: position,
//       width: 40,
//       height: 40,
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.blue,
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white, width: 2),
//         ),
//         child: const Icon(Icons.location_on, color: Colors.white, size: 20),
//       ),
//     );

//     _markers.clear();
//     _markers.add(marker);
//   }

//   // Set map controller
//   void setMapController(flutter_map.MapController controller) {
//     _flutterMapController.value = controller;
//   }

//   // Animate to user location
//   Future<void> animateToUserLocation() async {
//     if (_userLocation.value != null && _flutterMapController.value != null) {
//       _flutterMapController.value!.move(_userLocation.value!, _zoom.value);
//     }
//   }

//   // Add emergency marker
//   void addEmergencyMarker(LatLng position, String title) {
//     final marker = flutter_map.Marker(
//       point: position,
//       width: 40,
//       height: 40,
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.red,
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white, width: 2),
//         ),
//         child: const Icon(Icons.warning, color: Colors.white, size: 20),
//       ),
//     );

//     _markers.add(marker);
//   }

//   // Clear all markers except user location
//   void clearEmergencyMarkers() {
//     _markers.removeWhere(
//       (marker) =>
//           marker.child is! Container ||
//           (marker.child as Container).child is! Icon ||
//           ((marker.child as Container).child as Icon?)?.icon !=
//               Icons.location_on,
//     );
//   }

//   // Refresh location
//   Future<void> refreshLocation() async {
//     await _getCurrentLocation();
//   }
// }
