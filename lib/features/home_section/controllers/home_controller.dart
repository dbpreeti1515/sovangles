import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/data/notificationSection/notification_service.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/data/services/chat_service.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/home_section/models/report_nearby_model.dart';
import 'package:sovangels/features/home_section/widgets/show_report_detail.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class HomeScreenController extends GetxController {
  // ------------------ Google Map controller -----------------
  final Rx<GoogleMapController?> googleMapController = Rx<GoogleMapController?>(
    null,
  );
  late final NotificationService notificationService;
  late final HomeRepo userRepo;

  HomeScreenController({
    NotificationService? notificationService,
    HomeRepo? userRepo,
  }) {
    this.notificationService = notificationService ?? NotificationService();
    this.userRepo = userRepo ?? HomeRepo();
  }

  // final RxList<LatLng> listOfLatLng = <LatLng>[].obs;
  final RxList<HeatmapPoint> heatmapPoints = <HeatmapPoint>[].obs;
  final Rx<ReportNearbyModel?> reportNearbyModel = Rx<ReportNearbyModel?>(
    null,
  ); // Store full model data

  //---------------------------- Rx Variables ----------------------------------
  StreamSubscription<Position>? _positionStreamSubscription;
  final RxSet<Marker> markers = <Marker>{}.obs; // markers for the map
  final RxBool isLoading = false.obs; // for manage a loading state
  final Rx<LatLng?> userLocation = Rx<LatLng?>(null);
  final RxBool isSearchLocation = false.obs; // is search location
  final RxDouble zoom = 14.0.obs; // zoom
  final RxDouble bearing = 0.0.obs; // bearing

  // Rx variables to hold the custom icons for different colors
  Rx<BitmapDescriptor?> customIconRed = Rx<BitmapDescriptor?>(
    null,
  ); // red icon (DC2626)
  Rx<BitmapDescriptor?> customIconOrange = Rx<BitmapDescriptor?>(
    null,
  ); // orange icon (FF8C00)
  Rx<BitmapDescriptor?> customIconYellow = Rx<BitmapDescriptor?>(
    null,
  ); // yellow icon (FFD700)

  // Rx variables to hold the sos id and tracking user id
  final RxString sosId = RxString('');
  final RxString trackingUserId = RxString('');
  // ------------------- UI Helpers -------------------
  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  @visibleForTesting
  void showLoader(BuildContext context) {
    if (context.mounted) context.loaderOverlay.show();
  }

  @visibleForTesting
  void hideLoader(BuildContext context) {
    if (context.mounted) context.loaderOverlay.hide();
  }

  @visibleForTesting
  void showBottomSheet(BuildContext context, List<ReportDetailData> data) {
    showReportDetailsBottomSheet(context, data);
  }

  @visibleForTesting
  Future<BitmapDescriptor> getAssetBitmapDescriptor(String assetName) {
    return BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(20, 20)),
      assetName,
      bitmapScaling: MapBitmapScaling.auto,
    );
  }

  @visibleForTesting
  BitmapDescriptor getDefaultMarkerWithHue(double hue) {
    return BitmapDescriptor.defaultMarkerWithHue(hue);
  }

  @visibleForTesting
  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @visibleForTesting
  Future<List<Placemark>> getPlacemarks(double lat, double lng) async {
    return await placemarkFromCoordinates(lat, lng);
  }

  @override
  void onInit() {
    super.onInit();
    // Listen for real-time SOS location updates
    ChatService.instance.onSosLocationReceived = _handleSosLocationUpdate;
  }

  Future<void> _handleSosLocationUpdate(Map<String, dynamic> data) async {
    final incomingSosId = data['sosId'] as String?;
    final location = data['location'] as Map<String, dynamic>?;

    log("📍 Received SOS location update: $data");

    if (incomingSosId == sosId.value && location != null) {
      final coords = location['coordinates'] as List<dynamic>?;
      if (coords != null && coords.length == 2) {
        final lng = coords[0] is int
            ? (coords[0] as int).toDouble()
            : coords[0] as double;
        final lat = coords[1] is int
            ? (coords[1] as int).toDouble()
            : coords[1] as double;
        final pos = LatLng(lat, lng);

        log("📍 Updating SOS victim marker on Home to $lat, $lng");

        final marker = Marker(
          markerId: const MarkerId('sos_victim_marker'),
          position: pos,
          icon: await getAssetBitmapDescriptor(AppImagesPng.sosVictimMarker),
          infoWindow: const InfoWindow(title: 'Victim Location'),
        );

        markers.removeWhere((m) => m.markerId.value == 'sos_victim_marker');
        markers.add(marker);
        markers.refresh();
      }
    }
  }

  // ------------------- Load Custom Marker Icons -----------------
  Future<void> loadCustomMarkerIcon(BuildContext context) async {
    try {
      // Load red icon (DC2626)
      final iconRed = await getAssetBitmapDescriptor(AppImagesPng.dangerRed);
      customIconRed.value = iconRed;

      // Load orange icon (FF8C00)
      final iconOrange = await getAssetBitmapDescriptor(
        AppImagesPng.dangerOrange,
      );
      customIconOrange.value = iconOrange;

      // Load yellow icon (FFD700)
      final iconYellow = await getAssetBitmapDescriptor(
        AppImagesPng.dangerYellow,
      );
      customIconYellow.value = iconYellow;

      log("Custom marker icons loaded successfully (Red, Orange, Yellow).");
      // If markers are added before this, we need to refresh them
      // Refresh markers if we have heatmap points (data is available)
      if (heatmapPoints.isNotEmpty) {
        if (context.mounted) {
          addHeatmapMarkers(context);
        }
      }
    } catch (e) {
      log("Error loading custom marker icons: $e");
      // Fallback to default markers
      customIconRed.value = getDefaultMarkerWithHue(BitmapDescriptor.hueRed);
      customIconOrange.value = getDefaultMarkerWithHue(
        BitmapDescriptor.hueOrange,
      );
      customIconYellow.value = getDefaultMarkerWithHue(
        BitmapDescriptor.hueYellow,
      );
    }
  }

  // ------------------- Get Icon Based on Grid Color -----------------
  BitmapDescriptor _getIconForGridColor(String gridColor) {
    // Normalize color to uppercase and remove #
    final normalizedColor = gridColor.replaceAll('#', '').trim().toUpperCase();

    // Map API colors to icons
    switch (normalizedColor) {
      case 'DC2626': // Red
        return customIconRed.value ??
            getDefaultMarkerWithHue(BitmapDescriptor.hueRed);
      case 'FF8C00': // Orange
        return customIconOrange.value ??
            getDefaultMarkerWithHue(BitmapDescriptor.hueOrange);
      case 'FFD700': // Yellow
        return customIconYellow.value ??
            getDefaultMarkerWithHue(BitmapDescriptor.hueYellow);
      default:
        // Default to red if color doesn't match
        log("Unknown gridColor: $gridColor, defaulting to red icon");
        return customIconRed.value ??
            getDefaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  // ------------------- Request location permission -----------------
  Future<void> requestLocationPermission(BuildContext context) async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      if (context.mounted) {
        startLocationTracking(context);
      }
    } else {
      if (context.mounted) {
        showToast(AppStrings.locationPermissionRequired(context));
      }
    }
  }

  // ------------------- Get current location (One-time) -----------------
  Future<void> _getCurrentLocation(BuildContext context) async {
    try {
      isLoading.value = false;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latLng = LatLng(position.latitude, position.longitude);
      userLocation.value = latLng;

      // 🔥 MOVE CAMERA TO USER LOCATION
      if (googleMapController.value != null) {
        await googleMapController.value!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: latLng, zoom: zoom.value),
          ),
        );
      }

      // 🔁 Continue your existing logic
      await getReportNearby();
      await updateUserCurrentLocation(latLng);

      if (context.mounted) {
        addHeatmapMarkers(context);
      }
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
      final placemarks = await getPlacemarks(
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

  // ------------------- Add Heatmap Data Markers -----------------
  void addHeatmapMarkers(BuildContext context) {
    try {
      if (heatmapPoints.isEmpty) {
        return;
      }

      // Remove old heatmap markers by matching point IDs from current heatmap points
      final currentPointIds = heatmapPoints.map((p) => p.id).toSet();
      markers.removeWhere((m) => currentPointIds.contains(m.markerId.value));

      // Check if custom icons are loaded, if not log a warning
      final bool iconsLoaded =
          customIconRed.value != null &&
          customIconOrange.value != null &&
          customIconYellow.value != null;

      if (!iconsLoaded) {
        log(
          "⚠️ Custom marker icons not yet loaded, using default markers. Markers will refresh when icons load.",
        );
      }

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

        // Get icon based on gridColor from API
        final icon = _getIconForGridColor(point.gridColor);

        final marker = Marker(
          markerId: MarkerId(point.id), // ✅ STABLE ID
          position: LatLng(point.position.latitude, point.position.longitude),
          icon: icon,
          onTap: () {
            log(
              "🟢 Marker tapped → gridId=${point.id} "
              "(${latLng.latitude}, ${latLng.longitude}) "
              "gridColor=${point.gridColor}",
            );

            // Get all report IDs for this grid
            final reportIds = point.reportIds;
            log("📋 Report IDs for grid ${point.id}: $reportIds");

            if (context.mounted) {
              getReportDetails(point.reportIds, context);
            }
          },
        );

        markers.add(marker);
      }

      // Refresh markers to ensure UI updates
      markers.refresh();
      log("✅ Added ${markers.length} markers to map");
    } catch (e) {
      log("❌ Error adding heatmap markers: $e");
    }
  }

  // ------------------- On camera move -----------------
  void onCameraMove(CameraPosition position) {
    zoom.value = position.zoom;
    bearing.value = position.bearing;
    update();
  }

  /// Resets the map rotation to North (0 bearing)
  Future<void> resetMapRotation(BuildContext context) async {
    if (googleMapController.value == null) return;

    try {
      await googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: userLocation.value ?? LatLng(22.7196, 75.8577),
            zoom: zoom.value,
            bearing: 0.0,
            tilt: 0.0,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error resetting map rotation: $e');
    }
  }

  // ------------------- Get dynamic radius -----------------
  int getDynamicRadius(double zoom) {
    if (zoom >= 18) return 55;
    if (zoom >= 16) return 48;
    if (zoom >= 14) return 40;
    if (zoom >= 12) return 32;
    return 22;
  }

  // ------------------- Set map controller -----------------
  void setMapController(GoogleMapController controller) {
    googleMapController.value = controller;
  }

  // ------------------- Animate to user location -----------------
  Future<void> animateToUserLocation(BuildContext context) async {
    PermissionStatus status = await Permission.location.status;

    if (!status.isGranted) {
      status = await Permission.location.request();
    }

    if (!status.isGranted) {
      if (context.mounted) {
        showToast(AppStrings.locationPermissionRequired(context));
      }
      return;
    }

    // 🔥 FETCH LOCATION IF NULL
    if (userLocation.value == null) {
      if (context.mounted) {
        await _getCurrentLocation(context);
      }
    }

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
      icon: getDefaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(title: title),
    );
    markers.add(marker);
  }

  // ------------------- Clear emergency markers -----------------
  void clearEmergencyMarkers() {
    markers.removeWhere((m) => m.markerId.value.startsWith('emergency_'));
  }

  // ------------------- Refresh location -----------------
  Future<void> refreshLocation(BuildContext context) async {
    if (context.mounted) {
      await _getCurrentLocation(context);
    }
    // updateUserCurrentLocation is already called in _getCurrentLocation
  }

  // ------------------- Start continuous location tracking -----------------
  void startLocationTracking(BuildContext context) {
    if (_positionStreamSubscription != null) return;

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Update every 5 meters
    );

    _positionStreamSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            final latLng = LatLng(position.latitude, position.longitude);
            userLocation.value = latLng;

            log(
              "📍 User location updated: ${position.latitude}, ${position.longitude}",
            );

            updateUserCurrentLocation(
              LatLng(position.latitude, position.longitude),
            );

            if (context.mounted) {
              addHeatmapMarkers(context);
            }
          },
          onError: (e) {
            log("❌ Error in location stream: $e");
          },
        );
  }

  @override
  void onClose() {
    _positionStreamSubscription?.cancel();
    super.onClose();
  }

  // ************************* Api Calls *************************
  // ------------------- Get report nearby -----------------
  Future<void> getReportNearby() async {
    try {
      final response = await userRepo.getReportNearby();
      if (response['status'] == true && response['data'].isNotEmpty) {
        final nearbyModel = ReportNearbyModel.fromJson(response);
        reportNearbyModel.value = nearbyModel; // Store full model

        heatmapPoints.clear();
        if (nearbyModel.data.isNotEmpty) {
          for (var report in nearbyModel.data) {
            if (report.lat != 0.0 && report.lng != 0.0) {
              heatmapPoints.add(
                HeatmapPoint(
                  id: report.id, // ✅ API ID
                  position: LatLng(report.lat, report.lng),
                  gridColor: report.gridColor,
                  reportIds: report.reportIds,
                ),
              );
            }
          }
        }

        log("✅ Report nearby fetched: ${heatmapPoints.length} locations");
      } else {
        log("❌ Failed to fetch report nearby: ${response['message']}");
      }
    } catch (e) {
      log('❌ Error fetching report nearby: $e');
    }
  }

  // ------------------- Get all reporting IDs -----------------
  /// Returns a list of all report IDs from all nearby grids
  List<String> getAllReportingIds() {
    if (reportNearbyModel.value == null) {
      return [];
    }

    final List<String> allReportIds = [];
    for (var gridData in reportNearbyModel.value!.data) {
      allReportIds.addAll(gridData.reportIds);
    }

    // Remove duplicates and return
    return allReportIds.toSet().toList();
  }

  // ------------------- Get reporting IDs for a specific grid -----------------
  /// Returns report IDs for a specific grid ID
  List<String> getReportingIdsForGrid(String gridId) {
    if (reportNearbyModel.value == null) {
      return [];
    }

    final gridData = reportNearbyModel.value!.data.firstWhere(
      (data) => data.id == gridId,
      orElse: () => ReportNearbyData(
        id: '',
        reportCount: 0,
        lng: 0.0,
        lat: 0.0,
        gridColor: '',
        reportIds: [],
        gridId: 0,
      ),
    );

    return gridData.reportIds;
  }

  // ------------------- Update user location on server -----------------
  Future<void> updateUserCurrentLocation(LatLng? latLng) async {
    try {
      if (latLng == null) {
        log("User location is null, skipping server update");
        return;
      }
      // Get full address from coordinates
      final fullAddress = await getAddressFromCoordinates(latLng);
      final body = {
        "fullAddress": fullAddress,
        "latitude": latLng.latitude,
        "longitude": latLng.longitude,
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
  Future<void> getReportDetails(List<String> ids, BuildContext context) async {
    try {
      showLoader(context);
      final response = await userRepo.getReportDetails(ids);
      final model = GetReportDetailModel.fromJson(response);
      if (model.status == true &&
          model.data != null &&
          model.data!.isNotEmpty) {
        if (context.mounted) {
          showBottomSheet(context, model.data!);
        }
      }
    } catch (e) {
      log('Error getting report details: $e');
    } finally {
      hideLoader(context);
    }
  }
}

class HeatmapPoint {
  final String id;
  final LatLng position;
  final String gridColor;
  final List<String> reportIds;
  HeatmapPoint({
    required this.id,
    required this.position,
    required this.gridColor,
    required this.reportIds,
  });
}
