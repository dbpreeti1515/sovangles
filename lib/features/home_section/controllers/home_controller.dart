import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:sovangels/data/notificationSection/notification_service.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/home_section/models/report_nearby_model.dart';
import 'package:sovangels/features/home_section/widgets/show_report_detail.dart';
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

  // final RxList<LatLng> listOfLatLng = <LatLng>[].obs;
  final RxList<HeatmapPoint> heatmapPoints = <HeatmapPoint>[].obs;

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
        // addUserLocationMarker();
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

      // addUserLocationMarker();
      await getReportNearby();

      addHeatmapMarkers();
      print(
        "*************************heatmapPoints: ${heatmapPoints.length} ${heatmapPoints.toString()}",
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

  // ------------------- Add user location marker -----------------
  // void addUserLocationMarker() {
  //   try {
  //     if (userLocation.value == null) return;

  //     final location = userLocation.value!;

  //     // Validate coordinates
  //     if (location.latitude.isNaN ||
  //         location.longitude.isNaN ||
  //         location.latitude < -90 ||
  //         location.latitude > 90 ||
  //         location.longitude < -180 ||
  //         location.longitude > 180) {
  //       log(
  //         "Invalid user location coordinates: ${location.latitude}, ${location.longitude}",
  //       );
  //       return;
  //     }

  //     markers.removeWhere((m) => m.markerId.value == 'user_location');

  //     final marker = Marker(
  //       markerId: const MarkerId('user_location'),
  //       position: location,
  //       icon:
  //           customIcon.value ??
  //           BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
  //       infoWindow: InfoWindow(title: AppStrings.myCurrentLocation(context!)),
  //       onTap: () {
  //         print("User location marker tapped");
  //       },
  //     );
  //     markers.add(marker);
  //   } catch (e) {
  //     log("Error adding user location marker: $e");
  //   }
  // }

  // ------------------- Add Heatmap Data Markers -----------------
  void addHeatmapMarkers() {
    try {
      // Remove old heatmap markers
      markers.removeWhere((m) => m.markerId.value.startsWith('heatmap_'));

      if (heatmapPoints.isEmpty) return;

      for (final point in heatmapPoints) {
        final latLng = point.position;

        // Validate coordinates
        if (latLng.latitude.isNaN ||
            latLng.longitude.isNaN ||
            latLng.latitude < -90 ||
            latLng.latitude > 90 ||
            latLng.longitude < -180 ||
            latLng.longitude > 180) {
          log("❌ Invalid coords for id ${point.id}");
          continue;
        }

        final marker = Marker(
          markerId: MarkerId(point.id), // ✅ STABLE ID
          position: LatLng(point.position.latitude, point.position.longitude),
          icon:
              customIcon.value ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          onTap: () {
            log(
              "🟢 Marker tapped → reportId=${point.id} "
              "(${latLng.latitude}, ${latLng.longitude})",
            );

            getReportDetails(point.id, context!);
          },
        );

        markers.add(marker);
      }
    } catch (e) {
      log("❌ Error adding heatmap markers: $e");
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

  // ************************* Api Calls *************************
  // ------------------- Get report nearby -----------------
  Future<void> getReportNearby() async {
    try {
      final response = await userRepo.getReportNearby();
      if (response['status'] == true && response['data'] != null) {
        final reportNearbyModel = ReportNearbyModel.fromJson(response);

        heatmapPoints.clear();
        if (reportNearbyModel.data != null) {
          for (var report in reportNearbyModel.data!) {
            if (report.lat != null && report.lng != null) {
              heatmapPoints.add(
                HeatmapPoint(
                  id: report.sId!, // ✅ API ID
                  position: LatLng(report.lat!, report.lng!),
                ),
              );
            }
          }
        }

        // if (reportNearbyModel.data != null) {
        //   for (var reportData in reportNearbyModel.data!) {
        //     if (reportData.lat != null && reportData.lng != null) {
        //       listOfLatLng.add(LatLng(reportData.lat!, reportData.lng!));
        //     }
        //   }
        // }

        log("✅ Report nearby fetched: ${heatmapPoints.length} locations");
      } else {
        log("❌ Failed to fetch report nearby: ${response['message']}");
      }
    } catch (e) {
      log('❌ Error fetching report nearby: $e');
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

  // ------------------- Get report details -----------------
  Future<void> getReportDetails(String id, BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final response = await userRepo.getReportDetails(id);
      final model = GetReportDetailModel.fromJson(response);
      if (model.status == true && model.data != null) {
        final report = model.data!.first;
        if (context.mounted) {
          showReportDetailsBottomSheet(context, report);
        }
      }
    } catch (e) {
      log('Error getting report details: $e');
    } finally {
      context.loaderOverlay.hide();
    }
  }
}

class HeatmapPoint {
  final String id;
  final LatLng position;

  HeatmapPoint({required this.id, required this.position});
}
