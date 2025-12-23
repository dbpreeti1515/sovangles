import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:sovangels/data/notificationSection/notification_service.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/home_section/models/report_nearby_model.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class HomeScreenController extends GetxController {
  BuildContext? context;
  HomeScreenController({this.context});
  // ------------------ Google Map controller -----------------
  final Rx<GoogleMapController?> googleMapController = Rx<GoogleMapController?>(
    null,
  );
  final NotificationService notificationService = NotificationService();
  final HomeRepo userRepo = HomeRepo();

  final RxList<LatLng> listOfLatLng = <LatLng>[].obs;

  //---------------------------- Rx Variables ----------------------------------
  final RxSet<Marker> markers = <Marker>{}.obs; // markers for the map
  final RxBool isLoading = false.obs; // for manage a loading state
  final Rx<LatLng?> userLocation = Rx<LatLng?>(
    null,
  ); // user location (also used for initial map position)
  final RxBool isSearchLocation = false.obs; // is search location
  final RxDouble zoom = 14.0.obs; // zoom

  // Default fallback location (used when user location is not available)
  static const LatLng defaultLocation = LatLng(
    22.7196,
    75.8577,
  ); // Indore, India

  // Rx variable to hold the custom icon
  Rx<BitmapDescriptor?> customIcon = Rx<BitmapDescriptor?>(null); // custom icon

  // ------------------- Initialization -----------------
  @override
  void onInit() {
    super.onInit();
    Future.microtask(() async {
      // Notification service is already initialized in main.dart
      // Just request permission if not already granted
      await notificationService.requestPermission();
      await _requestLocationPermission();
    });
    loadCustomMarkerIcon();
  }

  // ------------------- Load Custom Marker Icon -----------------
  Future<void> loadCustomMarkerIcon() async {
    try {
      final icon = await BitmapDescriptor.asset(
        ImageConfiguration(size: Size(20, 20)),
        AppImagesPng.dangerImage,
        bitmapScaling: MapBitmapScaling.auto,
      );
      customIcon.value = icon;
      log("Custom marker icon loaded successfully.");
      // If markers are added before this, we need to refresh them
      if (userLocation.value != null) {
        addUserLocationMarker();
        addHeatmapMarkers();
      }
    } catch (e) {
      log("Error loading custom marker icon: $e");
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
        msg: AppStrings.locationPermissionRequired(context!),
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

      addUserLocationMarker();
      await getReportNearby();

      addHeatmapMarkers();
      print(
        "*************************listOfLatLng: ${listOfLatLng.length} ${listOfLatLng.toString()}",
      );
      // await animateToUserLocation();

      // Update user location on server after successfully getting location
      await updateUserCurrentLocation();

      // Fetch nearby reports
    } catch (e, stackTrace) {
      log("Error: $e");
      log("StackTrace: $stackTrace");
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------- Get address from coordinates -----------------
  Future<String> getAddressFromCoordinates(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        // Fallback to lat/lng string if geocoding fails
        return "${position.latitude}, ${position.longitude}";
      }

      final place = placemarks.first;

      final addressParts = [
        if (place.street != null && place.street!.isNotEmpty) place.street!,
        if (place.subLocality != null && place.subLocality!.isNotEmpty)
          place.subLocality!,
        if (place.locality != null && place.locality!.isNotEmpty)
          place.locality!,
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty)
          place.administrativeArea!,
        if (place.country != null && place.country!.isNotEmpty) place.country!,
      ];

      if (addressParts.isEmpty) {
        // Fallback to lat/lng string if no address parts found
        return "${position.latitude}, ${position.longitude}";
      }

      return addressParts.join(', ');
    } catch (e) {
      log('Error getting address from coordinates: $e');
      // Fallback to lat/lng string on error
      return "${position.latitude}, ${position.longitude}";
    }
  }

  // ------------------- Update user location on server -----------------
  Future<void> updateUserCurrentLocation() async {
    try {
      if (userLocation.value == null) {
        log("User location is null, skipping server update");
        return;
      }
      // Get full address from coordinates
      final fullAddress = await getAddressFromCoordinates(userLocation.value!);
      final body = {
        "fullAddress": fullAddress,
        "latitude": userLocation.value!.latitude,
        "longitude": userLocation.value!.longitude,
      };
      final response = await userRepo.updateUserCurrentLocation(body);
      if (response['status'] == true) {
        log("........... User current location updated: ${response['data']}");
      } else {
        throw Exception('Failed to update user current location');
      }
    } catch (e) {
      log('Error updating user current location: $e');
    }
  }

  // ------------------- Add user location marker -----------------
  void addUserLocationMarker() {
    try {
      if (userLocation.value == null) return;

      final location = userLocation.value!;

      // Validate coordinates
      if (location.latitude.isNaN ||
          location.longitude.isNaN ||
          location.latitude < -90 ||
          location.latitude > 90 ||
          location.longitude < -180 ||
          location.longitude > 180) {
        log(
          "Invalid user location coordinates: ${location.latitude}, ${location.longitude}",
        );
        return;
      }

      markers.removeWhere((m) => m.markerId.value == 'user_location');

      final marker = Marker(
        markerId: const MarkerId('user_location'),
        position: location,
        icon:
            customIcon.value ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(title: AppStrings.myCurrentLocation(context!)),
        onTap: () {
          print("User location marker tapped");
        },
      );
      markers.add(marker);
    } catch (e) {
      log("Error adding user location marker: $e");
    }
  }

  // ------------------- Add Heatmap Data Markers -----------------
  void addHeatmapMarkers() {
    try {
      markers.removeWhere((m) => m.markerId.value.startsWith('heatmap_point'));

      // Only add markers if we have valid data
      if (listOfLatLng.isEmpty) {
        return;
      }

      // Iterate and create a marker for each point
      for (int i = 0; i < listOfLatLng.length; i++) {
        final point = listOfLatLng[i];

        // Validate the point coordinates
        if (point.latitude.isNaN ||
            point.longitude.isNaN ||
            point.latitude < -90 ||
            point.latitude > 90 ||
            point.longitude < -180 ||
            point.longitude > 180) {
          log(
            "Invalid coordinates at index $i: ${point.latitude}, ${point.longitude}",
          );
          continue;
        }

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
          onTap: () {
            showDialog(
              context: context!,
              builder: (context) => AlertDialog(
                title: Text('Risk Zone ${i + 1}'),
                content: Text('Risk Zone ${i + 1}'),
                actions: [TextButton(onPressed: () {}, child: Text('Close'))],
              ),
            );
          },
        );
        markers.add(marker);
      }
    } catch (e) {
      log("Error adding heatmap markers: $e");
    }
  }

  // ------------------- On camera move -----------------
  void onCameraMove(CameraPosition position) {
    zoom.value = position.zoom;
    update();
  }

  // ------------------- Get dynamic radius -----------------
  int getDynamicRadius(double zoom) {
    log("Zoom: $zoom");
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
    PermissionStatus status = await Permission.location.status;

    // If not granted, request permission
    if (!status.isGranted) {
      status = await Permission.location.request();
    }

    if (status.isGranted) {
      if (userLocation.value != null && googleMapController.value != null) {
        await googleMapController.value!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: userLocation.value!, zoom: zoom.value),
          ),
        );
      }
    }
    // User denied permission permanently
    else if (status.isPermanentlyDenied) {
      Fluttertoast.showToast(
        msg: AppStrings.locationPermissionRequired(context!),
      );
      await openAppSettings();
    }
    // Normal denial
    else {
      Fluttertoast.showToast(
        msg: AppStrings.locationPermissionRequired(context!),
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
    // updateUserCurrentLocation is already called in _getCurrentLocation
  }

  // ------------------- Get report nearby -----------------
  Future<void> getReportNearby() async {
    try {
      final response = await userRepo.getReportNearby();
      if (response['status'] == true && response['data'] != null) {
        final reportNearbyModel = ReportNearbyModel.fromJson(response);

        listOfLatLng.clear();

        if (reportNearbyModel.data != null) {
          for (var reportData in reportNearbyModel.data!) {
            if (reportData.lat != null && reportData.lng != null) {
              listOfLatLng.add(LatLng(reportData.lat!, reportData.lng!));
            }
          }
        }

        log("✅ Report nearby fetched: ${listOfLatLng.length} locations");
      } else {
        log("❌ Failed to fetch report nearby: ${response['message']}");
      }
    } catch (e) {
      log('❌ Error fetching report nearby: $e');
    }
  }
}
