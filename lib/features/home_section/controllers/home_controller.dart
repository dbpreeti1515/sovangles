import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class HomeScreenController extends GetxController {
  BuildContext context;
  HomeScreenController({required this.context});

  // ------------------- Google Map controller -----------------
  final Rx<GoogleMapController?> googleMapController = Rx<GoogleMapController?>(
    null,
  );
  final Rx<LatLng> initialPosition = LatLng(51.5074, -0.1278).obs;
  final RxDouble zoom = 14.0.obs;

  //---------------------------- for markers ----------------------------------
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxBool isLoading = false.obs;
  final RxString currentLocation = ''.obs;
  final Rx<LatLng?> userLocation = Rx<LatLng?>(null);
  final RxBool isSearchLocation = false.obs;

  // Rx variable to hold the custom icon
  Rx<BitmapDescriptor?> customIcon = Rx<BitmapDescriptor?>(null);

  // ------------------- Initialization -----------------
  @override
  void onInit() {
    super.onInit();
    loadCustomMarkerIcon();
    _requestLocationPermission();
  }

  // ------------------- Load Custom Marker Icon -----------------
  Future<void> loadCustomMarkerIcon() async {
    try {
      final AppSizer sizer = AppSizer(context);
      final icon = await BitmapDescriptor.asset(
        ImageConfiguration(size: Size(sizer.w(20), sizer.h(20))),
        AppImagesPng.dangerImage,
      );
      customIcon.value = icon;
      print("Custom marker icon loaded successfully.");
      // If markers are added before this, we need to refresh them
      if (userLocation.value != null) {
        addUserLocationMarker();
        addHeatmapMarkers();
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
      Fluttertoast.showToast(
        msg: 'Location permission is required to show your position.',
      );
    }
  }

  // ------------------- Get current location -----------------
  Future<void> _getCurrentLocation() async {
    try {
      isLoading.value = true;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latLng = LatLng(position.latitude, position.longitude);
      userLocation.value = latLng;
      initialPosition.value = latLng;
      currentLocation.value =
          'Lat: ${latLng.latitude.toStringAsFixed(4)}, Lng: ${latLng.longitude.toStringAsFixed(4)}';

      addUserLocationMarker();
      addHeatmapMarkers();

      await animateToUserLocation();
    } catch (e, stackTrace) {
      print("Error: $e");
      print("StackTrace: $stackTrace");
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Add user location marker -----------------
  void addUserLocationMarker() {
    if (userLocation.value == null) return;

    markers.removeWhere((m) => m.markerId.value == 'user_location');

    final marker = Marker(
      markerId: const MarkerId('user_location'),
      position: userLocation.value!,
      icon:
          customIcon.value ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      infoWindow: const InfoWindow(title: 'My Current Location'),
    );
    markers.add(marker);
  }

  // ------------------- Add Heatmap Data Markers -----------------
  void addHeatmapMarkers() {
    final List<LatLng> fixedHeatmapPoints = [
      const LatLng(22.6987, 75.8817),
      const LatLng(22.710403, 75.850994),
    ];

    markers.removeWhere((m) => m.markerId.value.startsWith('heatmap_point'));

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
      markers.add(marker);
    }
  }

  // ------------------- On camera move -----------------
  void onCameraMove(CameraPosition position) {
    zoom.value = position.zoom;
    update();
  }

  // ------------------- Get dynamic radius -----------------
  int getDynamicRadius(double zoom) {
    print("Zoom: $zoom");
    if (zoom >= 18) return 150;
    if (zoom >= 17) return 120;
    if (zoom >= 16) return 100;
    if (zoom >= 15) return 80;
    if (zoom >= 12) return 50;
    return 18;
  }

  // ------------------- Set map controller -----------------
  void setMapController(GoogleMapController controller) {
    googleMapController.value = controller;
  }

  // ------------------- Animate to user location -----------------
  Future<void> animateToUserLocation() async {
    if (userLocation.value != null && googleMapController.value != null) {
      await googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: userLocation.value!, zoom: zoom.value),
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
    markers.add(marker);
  }

  // ------------------- Clear emergency markers -----------------
  void clearEmergencyMarkers() {
    markers.removeWhere((m) => m.markerId.value.startsWith('emergency_'));
  }

  // ------------------- Refresh location -----------------
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }
}
