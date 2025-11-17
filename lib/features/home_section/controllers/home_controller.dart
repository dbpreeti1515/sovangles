import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:sovangels/utils/constants/app_image_png.dart'; // Import for ImageConfiguration

class HomeScreenController extends GetxController {
  // ------------------- Google Map controller -----------------
  final Rx<GoogleMapController?> _googleMapController =
      Rx<GoogleMapController?>(null);

  // ------------------- Observable states -----------------
  final Rx<LatLng> _initialPosition = const LatLng(
    51.5074,
    -0.1278,
  ).obs; // Default London
  final RxDouble _zoom = 14.0.obs;

  //---------------------------- for markers ----------------------------------
  final RxSet<Marker> _markers = <Marker>{}.obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentLocation = ''.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final RxBool isSearchLocation = false.obs;

  // Rx variable to hold the custom icon
  Rx<BitmapDescriptor?> customIcon = Rx<BitmapDescriptor?>(null);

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
    loadCustomMarkerIcon(); // Load the custom icon on initialization
    _requestLocationPermission();
  }

  // ------------------- Load Custom Marker Icon -----------------
  Future<void> loadCustomMarkerIcon() async {
    try {
      final icon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(250, 250)),
        AppImagesPng.dangerImage,
      );
      customIcon.value = icon;
      print("Custom marker icon loaded successfully.");
      // If markers are added before this, we need to refresh them
      if (_userLocation.value != null) {
        addUserLocationMarker(); // Update the user's marker with the new icon
        addHeatmapMarkers(); // Update heatmap markers
      }
    } catch (e) {
      print("Error loading custom marker icon: $e");
      customIcon.value = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueBlue,
      );
    }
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
        snackPosition: SnackPosition.BOTTOM,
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

      addUserLocationMarker();
      addHeatmapMarkers(); // 🆕 Add markers for all fixed heatmap points

      await animateToUserLocation();
    } catch (e, stackTrace) {
      print("Error: $e");
      print("StackTrace: $stackTrace");
    } finally {
      _isLoading.value = false;
    }
  }

  // ------------------- Add user location marker -----------------
  void addUserLocationMarker() {
    if (_userLocation.value == null) return;

    _markers.removeWhere((m) => m.markerId.value == 'user_location');

    final marker = Marker(
      markerId: const MarkerId('user_location'),
      position: _userLocation.value!,
      icon:
          customIcon.value ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      infoWindow: const InfoWindow(title: 'My Current Location'),
    );
    _markers.add(marker);
  }

  // ------------------- Add Heatmap Data Markers -----------------
  void addHeatmapMarkers() {
    final List<LatLng> fixedHeatmapPoints = [
      const LatLng(22.6987, 75.8817),
      const LatLng(22.710403, 75.850994),
    ];

    _markers.removeWhere((m) => m.markerId.value.startsWith('heatmap_point'));

    // 2. Iterate and create a marker for each point
    for (int i = 0; i < fixedHeatmapPoints.length; i++) {
      final point = fixedHeatmapPoints[i];
      final markerId = MarkerId('heatmap_point_$i');
      String title = 'Risk Zone ${i + 1}';

      final marker = Marker(
        markerId: markerId,
        position: point,
        // Use the custom icon for these points too
        icon:
            customIcon.value ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: title),
      );
      _markers.add(marker);
    }
  }

  // ------------------- On camera move -----------------
  void onCameraMove(CameraPosition position) {
    _zoom.value = position.zoom;
    update();
  }

  // ------------------- Get dynamic radius -----------------
  int getDynamicRadius(double zoom) {
    print("Zoom: $zoom");
    if (zoom >= 18) return 150;
    if (zoom >= 17) return 120;
    if (zoom >= 16) return 100;
    if (zoom >= 15) return 80;
    // if (zoom >= 14) return 80;
    // if (zoom >= 12) return 60;
    if (zoom >= 12) return 50;
    return 18;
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
}
