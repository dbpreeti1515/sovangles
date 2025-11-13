import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';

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
  LatLng? _pendingUserMarker;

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
    loadCustomMarker();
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

  // ------------------- On camera move -----------------

  void onCameraMove(CameraPosition position) {
    _zoom.value = position.zoom;
    update(); // or use Rx if using Obx
  }

  // ------------------- Get dynamic radius -----------------

  int getDynamicRadius(double zoom) {
    print("Zoom: $zoom");
    if (zoom >= 18) return 90;
    if (zoom >= 16) return 100;
    if (zoom >= 14) return 80;
    if (zoom >= 12) return 40;
    if (zoom >= 10) return 30;
    return 10;
  }

  // ------------------- Add user location marker -----------------
  void _addUserLocationMarker(LatLng position) {
    final icon = customIcon.value;
    if (icon == null) {
      _pendingUserMarker = position;
      return;
    }

    final marker = Marker(
      markerId: const MarkerId('user_location'),
      position: position,
      icon: icon,
      infoWindow: const InfoWindow(title: 'You are here'),
    );

    _markers.clear();
    _markers.add(marker);
    _markers.refresh();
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

  // ------------------- Custom marker -----------------
  Future<AssetMapBitmap> getCustomMarker(
    String path, {
    double size = 64,
  }) async {
    return await BitmapDescriptor.asset(
      ImageConfiguration(size: Size(size, size)),
      path,
    );
  }

  Future<void> loadCustomMarker() async {
    try {
      final bytes = await _getBytesFromAsset(
        AppImagesPng.dangerImage,
        targetWidth: 30,
      );
      customIcon.value = BitmapDescriptor.fromBytes(bytes);
      final pendingPosition = _pendingUserMarker ?? _userLocation.value;
      if (pendingPosition != null) {
        _pendingUserMarker = null;
        _addUserLocationMarker(pendingPosition);
      }
    } catch (e) {
      debugPrint('Failed to load custom marker: $e');
    }
  }

  Future<Uint8List> _getBytesFromAsset(
    String path, {
    required int targetWidth,
  }) async {
    final ByteData data = await rootBundle.load(path);
    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: targetWidth,
    );
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ByteData? bytes = await frameInfo.image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return bytes!.buffer.asUint8List();
  }
}
