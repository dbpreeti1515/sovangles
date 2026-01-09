import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';
import 'package:sovangels/features/home_section/models/route_report_model.dart';

class MapController extends GetxController {
  // -------------------------Context------------------------------
  BuildContext? context;
  MapController({this.context});

  // --------------Instance Variables --------------
  final Dio dio = Dio();
  final HomeRepo userRepo = HomeRepo();

  // --------------------------Controllers --------------------------

  final Rx<GoogleMapController?> googleMapController = Rx<GoogleMapController?>(
    null,
  );

  // ---------------------------Text Editing Controllers --------------------------
  final pickupController = TextEditingController(); // for start Location
  final destinationController = TextEditingController(); // for end Location

  // ---------------------------Focus Nodes --------------------------
  final FocusNode pickupFocusNode = FocusNode(); // for start Location
  final FocusNode destinationFocusNode = FocusNode(); // for end Location

  // ---------------------------Observable States --------------------------

  final RxDouble zoom = 15.0.obs; // Current map zoom level
  final RxBool isLoading = false.obs; // for loading state
  final RxBool isRouteLoading = false.obs; // Loading state for route fetching

  final Rx<LatLng?> userLocation = Rx<LatLng?>(null); // Current user location
  final Rx<LatLng?> pickupLocation = Rx<LatLng?>(null); // start location cor.
  final Rx<LatLng?> destinationLocation = Rx<LatLng?>(null); // End location.

  final RxSet<Polyline> polylines = <Polyline>{}.obs; // blue line start to end
  final RxSet<Marker> locationMarkers = <Marker>{}.obs; // blue and red markers

  final RxSet<Polyline> incidentPolylines = <Polyline>{}.obs; // red edge report
  final RxSet<Circle> incidentCircles = <Circle>{}.obs; // red circle in report

  final RxString selectedRouteId = ''.obs; // ID of the currently selected route

  Rx<BitmapDescriptor?> customIcon = Rx<BitmapDescriptor?>(null); // Alert Icon

  final RxList<RouteReportData> routeReportData = <RouteReportData>[].obs;

  final Map<String, List<LatLng>> routePoints =
      {}; // Map of route IDs to their decoded coordinate points
  final Map<String, Polyline> basePolylines =
      {}; // Map of route IDs to their base polyline objects
  final Map<String, String> routeEncodedPolylines =
      {}; // Map of route IDs to their encoded polyline strings

  // Getter to check if routes are available
  bool get hasRoutes => basePolylines.isNotEmpty;

  // --------------------------- Route Tracking Variables --------------------------
  StreamSubscription<Position>? _positionStreamSubscription;
  final RxBool isNavigating = false.obs; // Whether user is currently navigating
  final RxInt currentProgressIndex =
      0.obs; // Current progress index on selected route
  static const double _wrongRouteThreshold =
      100.0; // meters - distance threshold for wrong route detection
  DateTime? _lastWrongRouteNotification; // To avoid spamming notifications

  static const Duration _wrongRouteToastCooldown = Duration(
    seconds: 10,
  ); // throttle for wrong-route toast

  // Default fallback location (used when location is unavailable or in simulator)
  static const LatLng defaultLocation = LatLng(
    22.7196,
    75.8577,
  ); // Indore, India

  // ******************************** Helper Methods ********************************

  // location permission
  Future<void> requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        await _getCurrentLocation();
      } else {
        if (context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.locationPermissionRequired(context!),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      if (context != null) {
        Fluttertoast.showToast(
          msg: AppStrings.failedToRequestLocationPermission(context!),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    }
  }

  // get current location
  Future<void> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);
      userLocation.value = latLng;

      await _setCurrentAddress(latLng); // for prefilled location

      // Set pickup location if not already set
      _ensurePickupDefaults(latLng);

      // Auto-start tracking if routes are available
      if (selectedRouteId.value.isNotEmpty &&
          basePolylines.isNotEmpty &&
          !isNavigating.value) {
        _startAutomaticTracking();
      }
    } catch (e) {
      debugPrint('Error getting current location: $e');

      // Use default location (Indore) as fallback for simulator or when location fails
      final latLng = defaultLocation;
      userLocation.value = latLng;

      await _setCurrentAddress(latLng); // for prefilled location

      // Set pickup location if not already set
      _ensurePickupDefaults(latLng);

      // Auto-start tracking if routes are available
      if (selectedRouteId.value.isNotEmpty &&
          basePolylines.isNotEmpty &&
          !isNavigating.value) {
        _startAutomaticTracking();
      }

      debugPrint('Using default location (Indore) as fallback');
      Fluttertoast.showToast(
        msg: 'Using default location (Indore)',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // set current address into textfield
  Future<void> _setCurrentAddress(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address =
            "${place.street}, ${place.subLocality}, ${place.locality}";
        pickupController.text = address;
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    }
  }

  /// Sets pickup location to current position if not already set
  void _ensurePickupDefaults(LatLng position) {
    if (pickupLocation.value != null) return;

    pickupLocation.value = position;
    _upsertLocationMarker(
      markerId: 'pickup_location',
      position: position,
      hue: BitmapDescriptor.hueBlue,
      title: 'Start',
    );
    _fetchRoutesIfReady();
  }

  // set map controller
  void setMapController(GoogleMapController controller) {
    googleMapController.value = controller;
  }

  /// Called when camera moves - updates zoom and incident circle radii
  void onCameraMove(CameraPosition position) {
    zoom.value = position.zoom;
    _updateIncidentCircleRadii();
  }

  /// Animates camera to user's current location
  Future<void> animateToUserLocation() async {
    if (userLocation.value == null || googleMapController.value == null) {
      return;
    }

    try {
      await googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: userLocation.value!, zoom: 15),
        ),
      );
    } catch (e) {
      debugPrint('Error animating to user location: $e');
    }
  }

  /// Manually refreshes the current location
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }

  /// Sets a custom location (useful for simulator testing)
  Future<void> setCustomLocation(LatLng customLocation) async {
    try {
      isLoading.value = true;
      userLocation.value = customLocation;
      await _setCurrentAddress(customLocation);
      _ensurePickupDefaults(customLocation);

      // Auto-start tracking if routes are available
      if (selectedRouteId.value.isNotEmpty &&
          basePolylines.isNotEmpty &&
          !isNavigating.value) {
        _startAutomaticTracking();
      }
    } catch (e) {
      debugPrint('Error setting custom location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Sets destination from deep link - gets user location first, then sets destination
  Future<void> setDestinationFromDeepLink(LatLng deepLinkLocation) async {
    try {
      isLoading.value = true;

      // First, get user's current location for pickup
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        final userLatLng = LatLng(position.latitude, position.longitude);
        userLocation.value = userLatLng;
        await _setCurrentAddress(userLatLng);
        _ensurePickupDefaults(userLatLng);
      } catch (e) {
        debugPrint('Error getting current location for deep link: $e');
        // If location fails, use default location
        final defaultLatLng = defaultLocation;
        userLocation.value = defaultLatLng;
        await _setCurrentAddress(defaultLatLng);
        _ensurePickupDefaults(defaultLatLng);
      }

      // Set destination from deep link
      await _setDestinationAddress(deepLinkLocation);
      setDestinationLocation(deepLinkLocation);

      // Automatically search for routes if both locations are set
      if (pickupLocation.value != null && destinationLocation.value != null) {
        // Small delay to ensure UI is ready
        Future.delayed(const Duration(milliseconds: 500), () {
          getAllRoutes();
        });
      }
    } catch (e) {
      debugPrint('Error setting destination from deep link: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Sets destination address into text field
  Future<void> _setDestinationAddress(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address =
            "${place.street}, ${place.subLocality}, ${place.locality}";
        destinationController.text = address;
      }
    } catch (e) {
      debugPrint('Error reverse geocoding destination: $e');
    }
  }

  /// Sets the start location and adds a marker
  void setPickupLocation(LatLng pos) {
    pickupLocation.value = pos;
    _upsertLocationMarker(
      markerId: 'pickup_location',
      position: pos,
      hue: BitmapDescriptor.hueBlue,
      title: 'Start',
    );
    _fetchRoutesIfReady();
  }

  /// Sets the end location and adds a marker
  void setDestinationLocation(LatLng pos) {
    destinationLocation.value = pos;
    _upsertLocationMarker(
      markerId: 'destination_location',
      position: pos,
      hue: BitmapDescriptor.hueRed,
      title: 'Destination',
    );
    _fetchRoutesIfReady();
  }

  /// Clears the pickup text field along with its map artifacts.
  void clearPickupSelection() {
    pickupController.clear();
    locationMarkers.clear();
    locationMarkers.refresh();
    _handlePickupCleared();
  }

  /// Clears the destination text field along with its map artifacts.
  void clearDestinationSelection() {
    destinationController.clear();
    locationMarkers.clear();
    locationMarkers.refresh();
    _handleDestinationCleared();
  }

  void _handlePickupCleared() {
    if (pickupController.text.trim().isNotEmpty) {
      return;
    }
    final hadPickup = pickupLocation.value != null;
    pickupLocation.value = null;
    _removeLocationMarkerById('pickup_location');

    if (hadPickup || basePolylines.isNotEmpty || polylines.isNotEmpty) {
      _resetRouteState();
    }
  }

  void _handleDestinationCleared() {
    if (destinationController.text.trim().isNotEmpty) {
      return;
    }
    final hadDestination = destinationLocation.value != null;
    destinationLocation.value = null;
    _removeLocationMarkerById('destination_location');

    if (hadDestination || basePolylines.isNotEmpty || polylines.isNotEmpty) {
      _resetRouteState();
    }
  }

  void _removeLocationMarkerById(String markerId) {
    var removed = false;
    locationMarkers.removeWhere((existing) {
      final shouldRemove = existing.markerId.value == markerId;
      removed = removed || shouldRemove;
      return shouldRemove;
    });
    if (removed) {
      locationMarkers.refresh();
    }
  }

  void _resetRouteState() {
    _stopNavigation();
    selectedRouteId.value = '';
    routePoints.clear();
    basePolylines.clear();
    routeEncodedPolylines.clear();
    incidentPolylines
      ..clear()
      ..refresh();
    incidentCircles
      ..clear()
      ..refresh();
    polylines
      ..clear()
      ..refresh();
  }
  // -------------------------- Route Management --------------------------

  // get all possible routes
  Future<void> getAllRoutes() async {
    if (pickupLocation.value == null ||
        destinationLocation.value == null ||
        pickupController.text.isEmpty ||
        destinationController.text.isEmpty) {
      if (context != null) {
        Fluttertoast.showToast(
          msg: AppStrings.pleaseSelectBothPickupAndDestinationLocations(
            context!,
          ),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
      return;
    }

    isRouteLoading.value = true;

    try {
      final origin =
          '${pickupLocation.value!.latitude},${pickupLocation.value!.longitude}';
      final destination =
          '${destinationLocation.value!.latitude},${destinationLocation.value!.longitude}';
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('Google Maps API key is not configured');
      }

      final url =
          'https://maps.googleapis.com/maps/api/directions/json?'
          'origin=$origin&destination=$destination&alternatives=true&key=$apiKey';

      final response = await dio.get(url);
      final data = response.data;

      if (data['status'] != 'OK') {
        final errorMsg = data['status'] ?? 'Unknown error';
        Fluttertoast.showToast(
          msg: 'Failed to fetch routes: $errorMsg',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      final List routes = data['routes'] ?? [];
      if (routes.isEmpty) {
        if (context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.noRoutesFoundBetweenSelectedLocations(context!),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        return;
      }

      // Process routes
      final Map<String, List<LatLng>> newRoutePoints = {};
      final Map<String, Polyline> newBasePolylines = {};
      final Map<String, String> newRouteEncodedPolylines = {};

      int colorIndex = 0;

      for (var route in routes) {
        final polylinePoints = route['overview_polyline']?['points'];
        if (polylinePoints == null) continue;

        final decodedPoints = _decodePolyline(polylinePoints);
        if (decodedPoints.isEmpty) continue;

        final id = 'route_$colorIndex';
        newRoutePoints[id] = decodedPoints;
        newRouteEncodedPolylines[id] = polylinePoints;

        newBasePolylines[id] = Polyline(
          polylineId: PolylineId(id),
          points: decodedPoints,
          width: 6,
          color: Colors.grey,
          consumeTapEvents: false,
          onTap: () => selectRoute(id),
        );

        colorIndex++;
      }

      if (newBasePolylines.isEmpty) {
        Fluttertoast.showToast(
          msg: 'No valid routes could be decoded.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      // Update state
      if (selectedRouteId.value.isEmpty) {
        selectedRouteId.value = newBasePolylines.keys.first;
      }

      routePoints
        ..clear()
        ..addAll(newRoutePoints);
      basePolylines
        ..clear()
        ..addAll(newBasePolylines);
      routeEncodedPolylines
        ..clear()
        ..addAll(newRouteEncodedPolylines);
      incidentPolylines.clear();
      incidentCircles.clear();

      _rebuildPolylineSet();

      // Zoom to show all routes on device screen after a short delay
      // This ensures the map is ready and polylines are rendered
      Future.delayed(const Duration(milliseconds: 400), () {
        _fitBoundsToRoutes(basePolylines.values.toSet());
      });

      // Fetch report routes for the selected route
      if (selectedRouteId.value.isNotEmpty &&
          newRouteEncodedPolylines.containsKey(selectedRouteId.value)) {
        final encodedPolyline = newRouteEncodedPolylines[selectedRouteId.value];
        if (encodedPolyline != null) {
          _fetchReportRoutes(encodedPolyline);
        }
      }

      // Auto-start tracking if routes are available and user location is set
      if (selectedRouteId.value.isNotEmpty &&
          userLocation.value != null &&
          !isNavigating.value) {
        // Small delay to ensure UI is ready
        Future.delayed(const Duration(milliseconds: 500), () {
          _startAutomaticTracking();
        });
      }
    } catch (e) {
      debugPrint('Error fetching routes: $e');
      if (context != null) {
        Fluttertoast.showToast(
          msg: AppStrings.failedToFetchRoutes(context!),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } finally {
      isRouteLoading.value = false;
    }
  }

  // select a route from the available alternatives
  void selectRoute(
    String routeId, {
    bool showError = true,
    BuildContext? context,
  }) {
    // Check if routes are available
    if (basePolylines.isEmpty) {
      if (showError) {
        if (context != null) {
          _showNoRoutesDialog(context);
        } else if (this.context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.noRoutesAvailable(this.context!),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
      return;
    }

    if (!basePolylines.containsKey(routeId)) {
      if (showError) {
        if (context != null) {
          _showNoRoutesDialog(context);
        } else if (this.context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.selectedRouteIsNoLongerAvailable(this.context!),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
      return;
    }

    final previousRouteId = selectedRouteId.value;
    selectedRouteId.value = routeId;

    // Fetch report routes for the newly selected route
    if (routeEncodedPolylines.containsKey(routeId)) {
      final encodedPolyline = routeEncodedPolylines[routeId];
      if (encodedPolyline != null) {
        _fetchReportRoutes(encodedPolyline);
      }
    }

    // If currently navigating and route changed, reset progress
    if (isNavigating.value &&
        previousRouteId != routeId &&
        previousRouteId.isNotEmpty) {
      currentProgressIndex.value = 0;
      _lastWrongRouteNotification = null;

      // Initialize progress for new route based on current location
      if (userLocation.value != null) {
        final points = routePoints[routeId];
        if (points != null && points.isNotEmpty) {
          int closestIndex = 0;
          double minDist = double.maxFinite;
          for (int i = 0; i < points.length; i++) {
            final dist = Geolocator.distanceBetween(
              userLocation.value!.latitude,
              userLocation.value!.longitude,
              points[i].latitude,
              points[i].longitude,
            );
            if (dist < minDist) {
              minDist = dist;
              closestIndex = i;
            }
          }
          currentProgressIndex.value = closestIndex;
        }
      }
    }

    _rebuildPolylineSet();

    // Zoom to show the selected route after route change
    if (basePolylines.containsKey(routeId)) {
      Future.delayed(const Duration(milliseconds: 200), () {
        _fitBoundsToRoutes({basePolylines[routeId]!});
      });
    }
  }

  /// Shows a dialog when no routes are available
  void _showNoRoutesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('No Routes Available'),
          content: const Text(
            'No routes are available for the selected locations. Please select pickup and destination locations first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // check if a route is currently selected
  bool isRouteSelected(String routeId) => selectedRouteId.value == routeId;

  // Get list of available route IDs
  List<String> get availableRouteIds => basePolylines.keys.toList();

  // change color of selected route with progress tracking
  void _rebuildPolylineSet() {
    final newPolylines = <Polyline>{};

    // 1) Add non-selected base routes first (background)
    basePolylines.forEach((id, route) {
      final isSelected = selectedRouteId.value == id;
      final points = routePoints[id];

      if (points == null || points.isEmpty) {
        newPolylines.add(
          route.copyWith(
            colorParam: isSelected
                ? AppColors.blueText1
                : AppColors.goldenAmber,
            widthParam: isSelected ? 7 : 5,
            zIndexParam: isSelected ? 4 : 1,
          ),
        );
        return;
      }

      // If not selected, draw as simple background polyline
      if (!isSelected || !isNavigating.value) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId(id),
            points: points,
            width: isSelected ? 7 : 5,
            color: isSelected ? AppColors.blueText1 : AppColors.goldenAmber,
            zIndex: isSelected ? 4 : 1,
            consumeTapEvents: false,
            onTap: () => selectRoute(id),
          ),
        );
        return;
      }

      // If navigating and this is the selected route, split into segments
      final progressIndex = currentProgressIndex.value.clamp(
        0,
        points.length - 1,
      );

      // Remaining segment - blue (from current position to destination)
      final remainingPoints = points.sublist(progressIndex);
      if (remainingPoints.length > 1) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId('${id}_remaining'),
            points: remainingPoints,
            width: 7,
            color: AppColors.blueText1,
            zIndex: 3,
            consumeTapEvents: false,
          ),
        );
      }

      // Completed segment - grey (from start to current position) should be drawn ON TOP
      final completedPoints = points.sublist(0, progressIndex + 1);
      if (completedPoints.length > 1) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId('${id}_completed'),
            points: completedPoints,
            width: 8,
            color: Colors.grey,
            zIndex: 5,
            consumeTapEvents: false,
          ),
        );
      }
    });

    // 2) Add incident highlight polylines last with high zIndex so they're always visible
    final incidentAdjusted = incidentPolylines
        .map((p) => p.copyWith(zIndexParam: 10))
        .toSet();
    newPolylines.addAll(incidentAdjusted);

    polylines
      ..clear()
      ..addAll(newPolylines);
    polylines.refresh();
  }

  // fetch routes when both start and end location are set
  void _fetchRoutesIfReady() {
    if (isRouteLoading.value ||
        pickupLocation.value == null ||
        destinationLocation.value == null) {
      return;
    }
    getAllRoutes();
  }

  // ******************************** Report Routes API ********************************
  /// Fetches report routes from the API using encoded polyline
  Future<void> _fetchReportRoutes(String encodedPolyline) async {
    try {
      final response = await userRepo.getEncodedPolyline(encodedPolyline);

      // Parse response using RouteReportModel
      final routeReportModel = RouteReportModel.fromJson(response);

      if (routeReportModel.status == true && routeReportModel.data != null) {
        // Process each report route and add markers
        routeReportData.value = routeReportModel.data!;
        for (var reportRoute in routeReportModel.data!) {
          final String? routeId = reportRoute.sId;
          final double? lat = reportRoute.lat;
          final double? lng = reportRoute.lng;

          if (routeId != null && lat != null && lng != null) {
            final position = LatLng(lat, lng);

            // Add marker for the incident
            addMarker(position);

            // Try to find the nearest route point and mark it as an incident
            final hit = findNearestRoutePoint(position, thresholdInMeters: 200);
            if (hit != null) {
              markRouteIncident(hit);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching report routes: $e');
      // Silently fail - don't show toast as this is a background operation
    }
  }

  // ******************************** Incident Management ********************************
  // The threshold defaults to 100m to make tapping easier on high-density routes.
  RoutePointHit? findNearestRoutePoint(
    LatLng tapPosition, {
    double thresholdInMeters = 100,
  }) {
    if (routePoints.isEmpty) return null;

    RoutePointHit? closestHit;
    double minDistance = thresholdInMeters;

    routePoints.forEach((polylineId, points) {
      for (var i = 0; i < points.length; i++) {
        final point = points[i];
        final distance = Geolocator.distanceBetween(
          tapPosition.latitude,
          tapPosition.longitude,
          point.latitude,
          point.longitude,
        );

        if (distance < minDistance) {
          minDistance = distance;
          closestHit = RoutePointHit(
            polylineId: polylineId,
            point: point,
            pointIndex: i,
          );
        }
      }
    });

    return closestHit;
  }

  // Danger line created when reports are created
  void markRouteIncident(RoutePointHit hit) {
    final points = routePoints[hit.polylineId];
    if (points == null || points.isEmpty) return;

    int startIndex = hit.pointIndex;
    int endIndex = hit.pointIndex;

    // expand segment to include adjacent points for better visibility
    if (startIndex > 0) {
      startIndex -= 1;
    }

    if (endIndex < points.length - 1) {
      endIndex += 1;
    }

    // handle edge cases
    if (startIndex == endIndex && points.length >= 2) {
      startIndex = (hit.pointIndex == 0) ? 0 : hit.pointIndex - 1;
      endIndex = (hit.pointIndex == points.length - 1)
          ? hit.pointIndex
          : hit.pointIndex + 1;
    }

    if (startIndex == endIndex) return;

    final highlightedSegment = points.sublist(startIndex, endIndex + 1);

    final highlightId =
        'incident_${hit.polylineId}_${hit.pointIndex}_${hit.point.latitude}_${hit.point.longitude}';

    // Ensure we remove any existing incident with same id
    incidentPolylines.removeWhere(
      (polyline) => polyline.polylineId.value == highlightId,
    );

    // Add incident with a high zIndex so it stays visible even after rebuilding base polylines
    incidentPolylines.add(
      Polyline(
        polylineId: PolylineId(highlightId),
        points: highlightedSegment,
        width: 10,
        color: Colors.red,
        zIndex: 10,
      ),
    );

    // Keep incidentPolylines in sync and rebuild display
    // removed invalid reassignment to RxSet (final). Not needed.
    _rebuildPolylineSet();
  }

  // add marker for danger zone
  void addMarker(LatLng center) {
    final markerId = MarkerId(
      'marker_${center.latitude}_${center.longitude}_${DateTime.now().millisecondsSinceEpoch}',
    );
    locationMarkers.add(
      Marker(
        markerId: markerId,
        position: center,
        icon:
            customIcon.value ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Incident'),
      ),
    );
    locationMarkers.refresh();
    googleMapController.value?.animateCamera(
      CameraUpdate.newLatLngZoom(center, 15),
    );
  }

  // ******************************** Marker Management ********************************

  // update or insert a start or end location marker
  void _upsertLocationMarker({
    required String markerId,
    required LatLng position,
    required double hue,
    required String title,
  }) {
    final marker = Marker(
      markerId: MarkerId(markerId),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      infoWindow: InfoWindow(title: title),
    );

    locationMarkers.removeWhere(
      (existing) => existing.markerId.value == markerId,
    );
    locationMarkers
      ..add(marker)
      ..refresh();
  }

  // ******************************** Route Navigation Tracking ********************************

  /// Automatically starts tracking when routes are available and user is moving
  Future<void> _startAutomaticTracking() async {
    if (selectedRouteId.value.isEmpty || basePolylines.isEmpty) {
      return;
    }

    if (isNavigating.value) {
      return;
    }

    // Request location permission if needed
    final status = await Permission.location.request();
    if (!status.isGranted) {
      return;
    }

    isNavigating.value = true;

    // Initialize progress based on user's current location
    if (userLocation.value != null) {
      final routeId = selectedRouteId.value;
      final points = routePoints[routeId];
      if (points != null && points.isNotEmpty) {
        // Find the closest starting point on the route
        int closestIndex = 0;
        double minDist = double.maxFinite;
        for (int i = 0; i < points.length; i++) {
          final dist = Geolocator.distanceBetween(
            userLocation.value!.latitude,
            userLocation.value!.longitude,
            points[i].latitude,
            points[i].longitude,
          );
          if (dist < minDist) {
            minDist = dist;
            closestIndex = i;
          }
        }
        currentProgressIndex.value = closestIndex;
      } else {
        currentProgressIndex.value = 0;
      }
    } else {
      currentProgressIndex.value = 0;
    }

    // Start location stream
    _startLocationTracking();
    _rebuildPolylineSet();
  }

  /// Stops navigation tracking (called automatically on cleanup)
  void _stopNavigation() {
    if (!isNavigating.value) return;

    isNavigating.value = false;
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    currentProgressIndex.value = 0;
    _lastWrongRouteNotification = null;

    _rebuildPolylineSet();
  }

  /// Starts continuous location tracking for navigation
  void _startLocationTracking() {
    // Use very frequent updates (every second) and zero distance filter to emulate Google Maps
    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 0, // Report every location update
      // timeInterval removed (not supported on iOS)
      // Geolocator will still provide ~1s updates depending on platform // Android: at most every 1000ms
    );

    _positionStreamSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            final userLatLng = LatLng(position.latitude, position.longitude);
            userLocation.value = userLatLng;

            // If routes are available but tracking not started, start it
            if (!isNavigating.value &&
                selectedRouteId.value.isNotEmpty &&
                basePolylines.isNotEmpty) {
              _startAutomaticTracking();
            }

            if (isNavigating.value && selectedRouteId.value.isNotEmpty) {
              _updateRouteProgress(userLatLng);
            }
          },
          onError: (error) {
            debugPrint('Error in location stream: $error');
            if (error is LocationServiceDisabledException && context != null) {
              Fluttertoast.showToast(
                msg: AppStrings.locationServicesDisabled(context!),
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            }
          },
        );
  }

  /// Updates route progress based on user's current location
  void _updateRouteProgress(LatLng userLoc) {
    final currentRouteId = selectedRouteId.value;
    final currentPoints = routePoints[currentRouteId];

    if (currentPoints == null || currentPoints.isEmpty) return;

    final _RouteSegmentMatch currentMatch = _findNearestPointOnRoute(
      routeId: currentRouteId,
      points: currentPoints,
      userLoc: userLoc,
      seedIndex: currentProgressIndex.value,
    );

    final bool isOffCurrentRoute = currentMatch.distance > _wrongRouteThreshold;

    if (isOffCurrentRoute) {
      final _RouteSegmentMatch? fallbackMatch = _findClosestRouteMatch(
        userLoc,
        excludeRouteId: currentRouteId,
      );

      final bool canSwitchToFallback =
          fallbackMatch != null &&
          fallbackMatch.distance <= _wrongRouteThreshold &&
          fallbackMatch.routeId != currentRouteId;

      if (canSwitchToFallback) {
        selectRoute(fallbackMatch.routeId, showError: false);
        if (context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.routeUpdatedToMatchYourCurrentDirection(context!),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        return;
      }

      _notifyWrongRoute();
      _rebuildPolylineSet();
      return;
    }

    if (currentMatch.pointIndex != currentProgressIndex.value) {
      currentProgressIndex.value = currentMatch.pointIndex;
      _rebuildPolylineSet();
      return;
    }

    // still update polylines occasionally to reflect very small moves
    _rebuildPolylineSet();
  }

  void _notifyWrongRoute() {
    final now = DateTime.now();
    if (_lastWrongRouteNotification == null ||
        now.difference(_lastWrongRouteNotification!) >
            _wrongRouteToastCooldown) {
      _lastWrongRouteNotification = now;
      if (context != null) {
        Fluttertoast.showToast(
          msg:
              AppStrings.youAreGoingTheWrongWayNoRouteAvailableToYourDestination(
                context!,
              ),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    }
  }

  _RouteSegmentMatch _findNearestPointOnRoute({
    required String routeId,
    required List<LatLng> points,
    required LatLng userLoc,
    int? seedIndex,
  }) {
    if (points.isEmpty) {
      return _RouteSegmentMatch(routeId, 0, double.infinity);
    }

    int nearestIndex = 0;
    double minDistance = double.maxFinite;

    if (seedIndex != null) {
      final int window = 30;
      final int start = (seedIndex - window).clamp(0, points.length - 1);
      final int end = (seedIndex + window).clamp(0, points.length - 1);

      for (int i = start; i <= end; i++) {
        final d = Geolocator.distanceBetween(
          userLoc.latitude,
          userLoc.longitude,
          points[i].latitude,
          points[i].longitude,
        );
        if (d < minDistance) {
          minDistance = d;
          nearestIndex = i;
        }
      }
    }

    if (minDistance > 50) {
      for (int i = 0; i < points.length; i++) {
        final d = Geolocator.distanceBetween(
          userLoc.latitude,
          userLoc.longitude,
          points[i].latitude,
          points[i].longitude,
        );
        if (d < minDistance) {
          minDistance = d;
          nearestIndex = i;
        }
      }
    }

    return _RouteSegmentMatch(routeId, nearestIndex, minDistance);
  }

  _RouteSegmentMatch? _findClosestRouteMatch(
    LatLng userLoc, {
    String? excludeRouteId,
  }) {
    _RouteSegmentMatch? closest;

    routePoints.forEach((id, points) {
      if (excludeRouteId != null && id == excludeRouteId) return;
      if (points.isEmpty) return;

      final match = _findNearestPointOnRoute(
        routeId: id,
        points: points,
        userLoc: userLoc,
      );

      if (closest == null || match.distance < closest!.distance) {
        closest = match;
      }
    });

    return closest;
  }

  // ********************************* Custom marker ********************************
  /// Loads the custom marker icon from assets
  Future<void> loadCustomMarkerIcon() async {
    try {
      final icon = await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(20, 20)),
        AppImagesPng.dangerRed,
      );
      customIcon.value = icon;
      debugPrint('Custom marker icon loaded successfully in MapController.');
    } catch (e) {
      debugPrint('Error loading custom marker icon: $e');
      customIcon.value = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueRed,
      );
    }
  }

  // ******************************** Map Utilities ********************************
  // fit camera bounds to show all routes with proper zoom for device screen
  void _fitBoundsToRoutes([Set<Polyline>? source]) {
    final Set<Polyline> routes = source ?? polylines.toSet();
    if (routes.isEmpty || googleMapController.value == null) return;

    LatLngBounds? bounds;

    // Calculate bounds from all polyline points
    for (var polyline in routes) {
      if (polyline.points.isEmpty) continue;

      for (var point in polyline.points) {
        if (bounds == null) {
          bounds = LatLngBounds(southwest: point, northeast: point);
        } else {
          bounds = LatLngBounds(
            southwest: LatLng(
              (point.latitude < bounds.southwest.latitude)
                  ? point.latitude
                  : bounds.southwest.latitude,
              (point.longitude < bounds.southwest.longitude)
                  ? point.longitude
                  : bounds.southwest.longitude,
            ),
            northeast: LatLng(
              (point.latitude > bounds.northeast.latitude)
                  ? point.latitude
                  : bounds.northeast.latitude,
              (point.longitude > bounds.northeast.longitude)
                  ? point.longitude
                  : bounds.northeast.longitude,
            ),
          );
        }
      }
    }

    // Also include location markers (pickup and destination) in bounds
    for (var marker in locationMarkers) {
      final point = marker.position;
      if (bounds == null) {
        bounds = LatLngBounds(southwest: point, northeast: point);
      } else {
        bounds = LatLngBounds(
          southwest: LatLng(
            (point.latitude < bounds.southwest.latitude)
                ? point.latitude
                : bounds.southwest.latitude,
            (point.longitude < bounds.southwest.longitude)
                ? point.longitude
                : bounds.southwest.longitude,
          ),
          northeast: LatLng(
            (point.latitude > bounds.northeast.latitude)
                ? point.latitude
                : bounds.northeast.latitude,
            (point.longitude > bounds.northeast.longitude)
                ? point.longitude
                : bounds.northeast.longitude,
          ),
        );
      }
    }

    if (bounds != null) {
      // Add a small delay to ensure map is ready, then zoom to bounds
      Future.delayed(const Duration(milliseconds: 300), () {
        if (googleMapController.value == null) return;

        try {
          // Use smaller padding (100) for better zoom on device screens
          // This ensures the polyline fits nicely on the screen
          googleMapController.value?.animateCamera(
            CameraUpdate.newLatLngBounds(bounds!, 100),
          );
        } catch (e) {
          debugPrint('Error fitting bounds: $e');
          // Fallback: try with larger padding if bounds calculation fails
          try {
            googleMapController.value?.animateCamera(
              CameraUpdate.newLatLngBounds(bounds!, 150),
            );
          } catch (e2) {
            debugPrint('Error with fallback bounds: $e2');
            // Last resort: zoom to center of bounds
            if (bounds != null) {
              final center = LatLng(
                (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
                (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
              );
              googleMapController.value?.animateCamera(
                CameraUpdate.newLatLngZoom(center, 14),
              );
            }
          }
        }
      });
    }
  }

  // update incident circle radii based on current zoom level
  void _updateIncidentCircleRadii() {
    if (incidentCircles.isEmpty) return;

    final updatedRadius = _getIncidentCircleRadius(zoom.value);
    final updatedCircles = incidentCircles
        .map((circle) => circle.copyWith(radiusParam: updatedRadius))
        .toSet();

    incidentCircles
      ..clear()
      ..addAll(updatedCircles);
    incidentCircles.refresh();
  }

  // get the appropriate circle radius based on zoom level
  double _getIncidentCircleRadius(double zoomLevel) {
    if (zoomLevel >= 20) return 15;
    if (zoomLevel >= 18) return 20;
    if (zoomLevel >= 16) return 25;
    if (zoomLevel >= 14) return 35;
    if (zoomLevel >= 12) return 60;
    if (zoomLevel >= 10) return 90;
    return 160;
  }

  // ******************************** Polyline Decoding ********************************

  // decode a Google Maps encoded polyline string into a list of LatLng coordinates

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      // Decode latitude
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      // Decode longitude
      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return poly;
  }

  // ------------------------- Life cycle methods -------------------------
  // @override
  // void onInit() {
  //   super.onInit();
  //   loadCustomMarkerIcon();
  //   requestLocationPermission();
  // }

  @override
  void onClose() {
    // Stop navigation tracking
    _stopNavigation();
    // Dispose controllers
    pickupController.dispose();
    destinationController.dispose();
    pickupFocusNode.dispose();
    destinationFocusNode.dispose();

    super.onClose();
  }
}

class RoutePointHit {
  RoutePointHit({
    required this.polylineId,
    required this.point,
    required this.pointIndex,
  });

  final String polylineId;
  final LatLng point;
  final int pointIndex;
}

class _RouteSegmentMatch {
  _RouteSegmentMatch(this.routeId, this.pointIndex, this.distance);

  final String routeId;
  final int pointIndex;
  final double distance;
}
