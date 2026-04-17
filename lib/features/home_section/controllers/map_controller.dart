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
import 'package:sovangels/data/services/chat_service.dart';
import 'dart:developer' show log;

enum TravelMode {
  driving,
  walking,
  bicycling,
  transit,
  twoWheeler, // Maps to bicycling for Google Maps API
}

extension TravelModeExtension on TravelMode {
  String get apiValue {
    switch (this) {
      case TravelMode.driving:
        return 'driving';
      case TravelMode.walking:
        return 'walking';
      case TravelMode.bicycling:
        return 'bicycling';
      case TravelMode.twoWheeler:
        return 'TWO_WHEELER';
      case TravelMode.transit:
        return 'transit';
    }
  }
}

class MapController extends GetxController {
  // --------------Instance Variables --------------
  late final Dio dio;
  late final HomeRepo userRepo;

  MapController({Dio? dio, HomeRepo? userRepo}) {
    this.dio = dio ?? Dio();
    this.userRepo = userRepo ?? HomeRepo();
  }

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

  final RxBool userPressedStart = false.obs;
  final RxBool showRoutesInHomeScreen =
      false.obs; // Track if routes should be shown in home screen
  final RxBool isEditingFromHome =
      false.obs; // Track if user is editing from home screen

  bool get canSearchRoute =>
      pickupLocation.value != null &&
      destinationLocation.value != null &&
      pickupController.text.trim().isNotEmpty &&
      destinationController.text.trim().isNotEmpty &&
      selectedVehicle.value != null &&
      !isRouteLoading.value;

  bool get canPressStart {
    if (!canSearchRoute) return false;

    if (basePolylines.isNotEmpty &&
        routeVehicle.value == selectedVehicle.value) {
      return false;
    }

    return true;
  }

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
  // Store route reports per route ID to avoid data sharing issues
  final Map<String, List<RouteReportData>> routeReportsByRouteId = {};

  final RxString routeDistance = ''.obs; // Distance for selected route
  final RxString routeDuration = ''.obs; // Duration for selected route
  final Map<String, Map<String, String>> routeDetails =
      {}; // Stores {distance, duration} for each routeId

  final Map<String, List<LatLng>> routePoints =
      {}; // Map of route IDs to their decoded coordinate points
  final Map<String, Polyline> basePolylines =
      {}; // Map of route IDs to their base polyline objects
  final Map<String, String> routeEncodedPolylines =
      {}; // Map of route IDs to their encoded polyline strings

  final RxString timeRemaining = ''.obs; // Time remaining for navigation
  final RxString distanceRemaining =
      ''.obs; // Distance remaining for navigation

  // Real-time distance and time from current location to destination
  final RxString realTimeDistance = ''.obs;
  final RxString realTimeDuration = ''.obs;
  final Map<String, int> routeIncidentCounts =
      {}; // Incident counts per route ID

  final RxList<String> currentCountries = <String>[].obs;

  // Travel mode selection
  // final Rx<TravelMode> selectedTravelMode = TravelMode.twoWheeler.obs;
  final Rx<TravelMode?> selectedVehicle = Rx<TravelMode?>(TravelMode.walking);
  final Rx<TravelMode?> routeVehicle = Rx<TravelMode?>(TravelMode.walking);

  // Compass/Bearing state
  final RxDouble bearing = 0.0.obs;

  // Getter to check if routes are available
  bool get hasRoutes => basePolylines.isNotEmpty;

  // List of available route IDs
  List<String> get availableRouteIds => basePolylines.keys.toList();

  // Rx variables to hold the sos id and tracking user id
  final RxString sosId = RxString('');
  final RxString trackingUserId = RxString('');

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

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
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

  @visibleForTesting
  Future<PermissionStatus> requestPermission() async {
    return await Permission.location.request();
  }

  // location permission
  Future<void> requestLocationPermission({
    BuildContext? context,
    bool forceUpdate = false,
  }) async {
    try {
      final status = await requestPermission();
      if (status.isGranted) {
        await _getCurrentLocation(forceUpdate: forceUpdate);
      } else {
        if (context != null) {
          showToast(AppStrings.locationPermissionRequired(context));
        }
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      if (context != null) {
        showToast(AppStrings.failedToRequestLocationPermission(context));
      }
    }
  }

  // get current location
  Future<void> _getCurrentLocation({bool forceUpdate = false}) async {
    try {
      isLoading.value = true;

      final position = await getCurrentPosition();

      final latLng = LatLng(position.latitude, position.longitude);
      userLocation.value = latLng;

      await _setCurrentAddress(
        latLng,
        forceUpdate: forceUpdate,
      ); // for prefilled location

      // Set pickup location if not already set
      _ensurePickupDefaults(latLng, forceUpdate: forceUpdate);

      // Auto-calculate routes if both locations are ready
      if (canSearchRoute) {
        getAllRoutes();
      }

      // Auto-start tracking if routes are available
      if (selectedRouteId.value.isNotEmpty &&
          basePolylines.isNotEmpty &&
          !isNavigating.value) {
        startAutomaticTracking();
      }
    } catch (e) {
      debugPrint('Error getting current location: $e');

      // Use default location (Indore) as fallback for simulator or when location fails
      final latLng = defaultLocation;
      userLocation.value = latLng;

      await _setCurrentAddress(
        latLng,
        forceUpdate: forceUpdate,
      ); // for prefilled location

      // Set pickup location if not already set
      _ensurePickupDefaults(latLng, forceUpdate: forceUpdate);

      // Auto-calculate routes if both locations are ready
      if (canSearchRoute) {
        getAllRoutes();
      }

      // Auto-start tracking if routes are available
      if (selectedRouteId.value.isNotEmpty &&
          basePolylines.isNotEmpty &&
          !isNavigating.value) {
        startAutomaticTracking();
      }

      debugPrint('Using default location (Indore) as fallback');
    } finally {
      isLoading.value = false;
    }
  }

  // set current address into textfield
  Future<void> _setCurrentAddress(
    LatLng position, {
    bool forceUpdate = false,
  }) async {
    try {
      final placemarks = await getPlacemarks(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address =
            "${place.street}, ${place.subLocality}, ${place.locality}";

        if (forceUpdate || pickupController.text.trim().isEmpty) {
          pickupController.text = address;
        }

        if (place.isoCountryCode != null && place.isoCountryCode!.isNotEmpty) {
          currentCountries.value = [place.isoCountryCode ?? ''];
          log("Current country set to: ${place.isoCountryCode}");
        }
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    }
  }

  /// Sets pickup location to current position if not already set
  void _ensurePickupDefaults(LatLng position, {bool forceUpdate = false}) {
    if (!forceUpdate && pickupLocation.value != null) return;

    pickupLocation.value = position;
    _upsertLocationMarker(
      markerId: 'pickup_location',
      position: position,
      hue: BitmapDescriptor.hueBlue,
      title: 'Start',
    );
    // _fetchRoutesIfReady();
  }

  // set map controller
  void setMapController(GoogleMapController controller) {
    googleMapController.value = controller;
  }

  /// Called when camera moves - updates zoom and incident circle radii
  void onCameraMove(CameraPosition position) {
    zoom.value = position.zoom;
    bearing.value = position.bearing;
    _updateIncidentCircleRadii();
  }

  /// Resets the map rotation to North (0 bearing)
  Future<void> resetMapRotation() async {
    if (googleMapController.value == null) return;

    try {
      await googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: userLocation.value ?? defaultLocation,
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
      _upsertLocationMarker(
        markerId: 'pickup_location',
        position: userLocation.value!,
        hue: BitmapDescriptor.hueBlue,
        title: 'Start',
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
        startAutomaticTracking();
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
          // Requires a BuildContext, so leave to UI layer
          // to trigger getAllRoutes with proper context.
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
    userPressedStart.value = false;
    pickupLocation.value = pos;
    _upsertLocationMarker(
      markerId: 'pickup_location',
      position: pos,
      hue: BitmapDescriptor.hueBlue,
      title: 'Start',
    );
    // _fetchRoutesIfReady();
  }

  /// Sets the end location and adds a marker
  void setDestinationLocation(LatLng pos) {
    userPressedStart.value = false;
    destinationLocation.value = pos;
    _upsertLocationMarker(
      markerId: 'destination_location',
      position: pos,
      hue: BitmapDescriptor.hueRed,
      title: 'Destination',
    );
    // _fetchRoutesIfReady();
  }

  /// Clears the pickup text field along with its map artifacts.
  void clearPickupSelection() {
    pickupController.clear();
    _removeLocationMarkerById('pickup_location');
    _handlePickupCleared();
  }

  /// Clears the destination text field along with its map artifacts.
  void clearDestinationSelection() {
    destinationController.clear();
    _removeLocationMarkerById('destination_location');
    _handleDestinationCleared();
  }

  void _handlePickupCleared() {
    if (pickupController.text.trim().isNotEmpty) return;

    final hadPickup = pickupLocation.value != null;

    pickupLocation.value = null;

    if (hadPickup || basePolylines.isNotEmpty || polylines.isNotEmpty) {
      _resetRouteState();
    }
  }

  void _handleDestinationCleared() {
    if (destinationController.text.trim().isNotEmpty) return;

    final hadDestination = destinationLocation.value != null;

    destinationLocation.value = null;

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
    stopNavigation();

    selectedRouteId.value = '';
    routeVehicle.value = null;
    userPressedStart.value = false;
    showRoutesInHomeScreen.value = false;
    isEditingFromHome.value = false;

    polylines.clear();
    incidentPolylines.clear();
    incidentCircles.clear();

    // Selectively remove markers instead of clearing all
    locationMarkers.removeWhere((marker) {
      final id = marker.markerId.value;
      if (id == 'pickup_location') {
        return pickupLocation.value == null;
      }
      if (id == 'destination_location') {
        return destinationLocation.value == null;
      }
      return true; // Remove route-specific incident markers
    });

    polylines.refresh();
    incidentPolylines.refresh();
    incidentCircles.refresh();
    locationMarkers.refresh();

    basePolylines.clear();
    routePoints.clear();
    routeEncodedPolylines.clear();
    routeReportsByRouteId.clear();
    routeIncidentCounts.clear();
    routeReportData.clear();
    routeDetails.clear();

    routeDistance.value = '';
    routeDuration.value = '';
    realTimeDistance.value = '';
    realTimeDuration.value = '';
    timeRemaining.value = '';
    distanceRemaining.value = '';
  }

  /// Public method to clear routes and reset route state
  void clearRoutes() {
    showRoutesInHomeScreen.value = false;
    isEditingFromHome.value = false;
    _resetRouteState();
  }
  // -------------------------- Route Management --------------------------

  /// Sets the travel mode for route calculation

  void setTravelMode(TravelMode mode) {
    selectedVehicle.value = mode;

    if (routeVehicle.value != mode) {
      userPressedStart.value = false;
    }
  }

  // get all possible routes
  Future<void> getAllRoutes([BuildContext? context]) async {
    final effectiveContext = context ?? Get.context;

    if (pickupLocation.value == null ||
        destinationLocation.value == null ||
        pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      if (effectiveContext != null) {
        Fluttertoast.showToast(
          msg: AppStrings.pleaseSelectBothPickupAndDestinationLocations(
            effectiveContext,
          ),
        );
      }
      return;
    }

    if (selectedVehicle.value == null) {
      Fluttertoast.showToast(msg: 'Please select travel mode');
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

      final selectedMode = selectedVehicle.value!;
      final travelMode = selectedMode.apiValue;

      final url =
          'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=$origin'
          '&destination=$destination'
          '&mode=$travelMode'
          '&alternatives=true'
          '&key=$apiKey';

      final response = await dio.get(url);
      final data = response.data;

      if (data['status'] != 'OK') {
        Fluttertoast.showToast(
          msg: 'Failed to fetch routes: ${data['status']}',
        );
        return;
      }

      final List routes = data['routes'] ?? [];
      if (routes.isEmpty) {
        if (effectiveContext != null) {
          Fluttertoast.showToast(
            msg: AppStrings.noRoutesFoundBetweenSelectedLocations(
              effectiveContext,
            ),
          );
        }
        return;
      }

      /// ---------------- ROUTE BUILDING ----------------
      final Map<String, List<LatLng>> newRoutePoints = {};
      final Map<String, Polyline> newBasePolylines = {};
      final Map<String, String> newRouteEncodedPolylines = {};
      final Map<String, Map<String, String>> newRouteDetails = {};

      int index = 0;

      for (final route in routes) {
        final encoded = route['overview_polyline']?['points'];
        if (encoded == null) continue;

        final points = _decodePolyline(encoded);
        if (points.isEmpty) continue;

        final routeId = 'route_$index';

        newRoutePoints[routeId] = points;
        newRouteEncodedPolylines[routeId] = encoded;

        final leg = route['legs']?[0];
        if (leg != null) {
          newRouteDetails[routeId] = {
            'distance': leg['distance']['text'],
            'duration': leg['duration']['text'],
            'durationValue': leg['duration']['value'].toString(),
            'label': index == 0 ? 'Fastest' : 'Balanced',
          };
        }

        newBasePolylines[routeId] = Polyline(
          polylineId: PolylineId(routeId),
          points: points,
          width: 6,
          color: Colors.grey,
          consumeTapEvents: false,
          onTap: () => selectRoute(routeId),
        );

        index++;
      }

      if (newBasePolylines.isEmpty) return;

      /// ---------------- STATE RESET ----------------
      stopNavigation();

      routePoints
        ..clear()
        ..addAll(newRoutePoints);

      basePolylines
        ..clear()
        ..addAll(newBasePolylines);

      routeEncodedPolylines
        ..clear()
        ..addAll(newRouteEncodedPolylines);

      routeDetails
        ..clear()
        ..addAll(newRouteDetails);

      incidentPolylines.clear();
      incidentCircles.clear();
      routeReportsByRouteId.clear();
      routeIncidentCounts.clear();

      selectedRouteId.value = newBasePolylines.keys.first;

      final details = routeDetails[selectedRouteId.value]!;
      routeDistance.value = details['distance']!;
      routeDuration.value = details['duration']!;

      /// ⭐ VERY IMPORTANT
      //showRoutesInHomeScreen.value = true;

      /// Initial draw (routes only)
      _rebuildPolylineSet();

      /// Lock vehicle
      routeVehicle.value = selectedMode;
      userPressedStart.value = true;

      /// Fit camera
      Future.delayed(const Duration(milliseconds: 400), () {
        _fitBoundsToRoutes(basePolylines.values.toSet());
      });

      /// ---------------- FETCH INCIDENTS ----------------
      for (final entry in newRouteEncodedPolylines.entries) {
        await _fetchReportRoutes(entry.key, entry.value);
      }

      /// 🔴 Rebuild again AFTER incidents are added
      _rebuildPolylineSet();

      /// Auto navigation
      if (userLocation.value != null && !isNavigating.value) {
        Future.delayed(
          const Duration(milliseconds: 500),
          startAutomaticTracking,
        );
      }

      if (userLocation.value != null) {
        _updateRealTimeDistanceAndTime(userLocation.value!);
      }
    } catch (e) {
      debugPrint('Error fetching routes: $e');
      if (effectiveContext != null) {
        Fluttertoast.showToast(
          msg: AppStrings.failedToFetchRoutes(effectiveContext),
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
        }
      }
      return;
    }

    if (!basePolylines.containsKey(routeId)) {
      if (showError) {
        if (context != null) {
          _showNoRoutesDialog(context);
        }
      }
      return;
    }

    final previousRouteId = selectedRouteId.value;
    selectedRouteId.value = routeId;

    // Update distance and duration
    if (routeDetails.containsKey(routeId)) {
      routeDistance.value = routeDetails[routeId]!['distance']!;
      routeDuration.value = routeDetails[routeId]!['duration']!;
    }

    // Update real-time distance and time when route is selected
    if (userLocation.value != null) {
      _updateRealTimeDistanceAndTime(userLocation.value!);
    }

    // Update routeReportData with reports for the newly selected route
    if (routeReportsByRouteId.containsKey(routeId)) {
      routeReportData.value = routeReportsByRouteId[routeId]!;
    } else {
      routeReportData.clear();
    }

    // Fetch report routes for the newly selected route
    if (routeEncodedPolylines.containsKey(routeId)) {
      final encodedPolyline = routeEncodedPolylines[routeId];
      if (encodedPolyline != null) {
        _fetchReportRoutes(routeId, encodedPolyline);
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

  void _rebuildPolylineSet() {
    final Set<Polyline> newPolylines = {};

    final List<PatternItem> patterns = const <PatternItem>[];

    // 1️⃣ BASE ROUTES
    basePolylines.forEach((id, route) {
      final bool isSelected = selectedRouteId.value == id;
      final List<LatLng>? points = routePoints[id];

      if (points == null || points.isEmpty) return;

      // ── Not navigating OR not selected
      if (!isNavigating.value || !isSelected) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId(id),
            points: points,
            width: isSelected ? 7 : 5,
            color: isSelected ? AppColors.blueText1 : AppColors.goldenAmber,
            zIndex: isSelected ? 3 : 1,
            consumeTapEvents: false,
            onTap: () => selectRoute(id),
          ),
        );
        return;
      }

      // ── Navigating + selected → split route
      final int progressIndex = currentProgressIndex.value.clamp(
        0,
        points.length - 1,
      );

      // Remaining segment
      final remainingPoints = points.sublist(progressIndex);
      if (remainingPoints.length > 1) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId('${id}_remaining'),
            points: remainingPoints,
            width: 7,
            color: AppColors.blueText1,
            zIndex: 4,
            patterns: patterns,
          ),
        );
      }

      // Completed segment
      final completedPoints = points.sublist(0, progressIndex + 1);
      if (completedPoints.length > 1) {
        newPolylines.add(
          Polyline(
            polylineId: PolylineId('${id}_completed'),
            points: completedPoints,
            width: 8,
            color: Colors.grey,
            zIndex: 2,
            patterns: patterns,
          ),
        );
      }
    });

    // 2️⃣ INCIDENT POLYLINES — ALWAYS ADD LAST (VERY IMPORTANT)
    for (final incident in incidentPolylines) {
      newPolylines.add(incident.copyWith(zIndexParam: 10));
    }

    // 3️⃣ APPLY
    polylines
      ..clear()
      ..addAll(newPolylines)
      ..refresh();
  }

  // ******************************** Report Routes API ********************************
  /// Fetches report routes from the API using encoded polyline
  Future<void> _fetchReportRoutes(
    String routeId,
    String encodedPolyline,
  ) async {
    try {
      final response = await userRepo.getEncodedPolyline(encodedPolyline);

      // Parse response using RouteReportModel
      final routeReportModel = RouteReportModel.fromJson(response);

      if (routeReportModel.status == true && routeReportModel.data != null) {
        // Store route reports per route ID to avoid data sharing
        routeReportsByRouteId[routeId] = routeReportModel.data!;

        // Update routeReportData with reports for the currently selected route
        if (selectedRouteId.value == routeId) {
          routeReportData.value = routeReportModel.data!;
        }

        // Count incidents for this specific route
        int count = routeReportModel.data!.length;
        routeIncidentCounts[routeId] = count;

        for (var reportRoute in routeReportModel.data!) {
          final double? lat = reportRoute.lat;
          final double? lng = reportRoute.lng;

          if (lat != null && lng != null) {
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

        // Recalculate "Safest" label once we have counts for all routes
        _updateSafestLabel();
      }
    } catch (e) {
      debugPrint('Error fetching report routes for $routeId: $e');
    }
  }

  void _updateSafestLabel() {
    if (routeDetails.isEmpty || routeIncidentCounts.isEmpty) return;

    // Find the route with minimum incidents (safest)
    String? safestId;
    int minIncidents = 999999;

    // Only consider routes that have incident counts
    routeDetails.forEach((id, detail) {
      final count = routeIncidentCounts[id] ?? 0;
      if (count < minIncidents) {
        minIncidents = count;
        safestId = id;
      }
    });

    // If no routes have incidents, don't update labels
    if (safestId == null || minIncidents == 999999) {
      return;
    }

    // Update labels: Fastest, Safest, Balanced
    routeDetails.forEach((id, detail) {
      final bool isFastest =
          detail['label'] == 'Fastest' || detail['label'] == 'Fastest & Safest';
      final bool isSafest = id == safestId;

      if (isFastest && isSafest) {
        detail['label'] = 'Fastest & Safest';
      } else if (isSafest) {
        detail['label'] = 'Safest';
      } else if (isFastest) {
        detail['label'] = 'Fastest';
      } else {
        detail['label'] = 'Balanced';
      }
    });

    selectedRouteId.refresh();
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

  @visibleForTesting
  Future<BitmapDescriptor> getAssetBitmapDescriptor(String assetName) {
    return BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(36, 36)),
      assetName,
      bitmapScaling: MapBitmapScaling.auto,
    );
  }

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
  Future<void> startAutomaticTracking({BuildContext? context}) async {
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
    _startLocationTracking(context: context);
    _rebuildPolylineSet();
  }

  /// Stops navigation tracking (called automatically on cleanup)
  void stopNavigation() {
    if (!isNavigating.value) return;

    isNavigating.value = false;
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    currentProgressIndex.value = 0;
    _lastWrongRouteNotification = null;

    _rebuildPolylineSet();
  }

  /// Starts continuous location tracking for navigation
  void _startLocationTracking({BuildContext? context}) {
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

            // Update real-time distance and time from current location to destination
            if (destinationLocation.value != null &&
                selectedRouteId.value.isNotEmpty) {
              _updateRealTimeDistanceAndTime(userLatLng);
            }

            // If routes are available but tracking not started, start it
            if (!isNavigating.value &&
                selectedRouteId.value.isNotEmpty &&
                basePolylines.isNotEmpty) {
              startAutomaticTracking();
            }

            if (isNavigating.value && selectedRouteId.value.isNotEmpty) {
              _updateRouteProgress(userLatLng, context: context);
            }
          },
          onError: (error) {
            debugPrint('Error in location stream: $error');
            if (error is LocationServiceDisabledException && context != null) {
              Fluttertoast.showToast(
                msg: AppStrings.locationServicesDisabled(context),
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            }
          },
        );
  }

  /// Updates route progress based on user's current location
  void _updateRouteProgress(LatLng userLoc, {BuildContext? context}) {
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
        selectRoute(fallbackMatch.routeId, showError: false, context: context);
        if (context != null) {
          Fluttertoast.showToast(
            msg: AppStrings.routeUpdatedToMatchYourCurrentDirection(context),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        return;
      }

      _notifyWrongRoute(context: context);
      _rebuildPolylineSet();
      return;
    }

    if (currentMatch.pointIndex != currentProgressIndex.value) {
      currentProgressIndex.value = currentMatch.pointIndex;
      _updateRemainingInfo(
        currentPoints,
        currentMatch.pointIndex,
        currentRouteId,
      );
      _rebuildPolylineSet();
      return;
    }

    // still update polylines occasionally to reflect very small moves
    _rebuildPolylineSet();
  }

  /// Updates real-time distance and time from current location to destination
  void _updateRealTimeDistanceAndTime(LatLng currentLocation) {
    if (destinationLocation.value == null ||
        selectedRouteId.value.isEmpty ||
        !routePoints.containsKey(selectedRouteId.value)) {
      realTimeDistance.value = '';
      realTimeDuration.value = '';
      return;
    }

    final routeId = selectedRouteId.value;
    final points = routePoints[routeId];
    if (points == null || points.isEmpty) {
      realTimeDistance.value = '';
      realTimeDuration.value = '';
      return;
    }

    // Find the nearest point on the route from current location
    final nearestMatch = _findNearestPointOnRoute(
      routeId: routeId,
      points: points,
      userLoc: currentLocation,
      seedIndex: null,
    );

    if (nearestMatch.pointIndex >= points.length - 1) {
      realTimeDistance.value = '0 m';
      realTimeDuration.value = 'Arrived';
      return;
    }

    // Calculate remaining distance from nearest point to destination
    double remainingDistMeters = 0;
    for (int i = nearestMatch.pointIndex; i < points.length - 1; i++) {
      remainingDistMeters += Geolocator.distanceBetween(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }

    // Format distance
    if (remainingDistMeters < 1000) {
      realTimeDistance.value = '${remainingDistMeters.round()} m';
    } else {
      realTimeDistance.value =
          '${(remainingDistMeters / 1000).toStringAsFixed(1)} km';
    }

    // Calculate time based on route details
    final detail = routeDetails[routeId];
    if (detail != null) {
      final totalSec = double.tryParse(detail['durationValue'] ?? '0') ?? 0;

      // Calculate total distance for reference
      double totalDist = 0;
      for (int i = 0; i < points.length - 1; i++) {
        totalDist += Geolocator.distanceBetween(
          points[i].latitude,
          points[i].longitude,
          points[i + 1].latitude,
          points[i + 1].longitude,
        );
      }

      if (totalDist > 0 && totalSec > 0) {
        final remainingSec = (remainingDistMeters / totalDist) * totalSec;
        final minutes = (remainingSec / 60).round();
        if (minutes < 1) {
          realTimeDuration.value = '< 1 min';
        } else if (minutes < 60) {
          realTimeDuration.value = '$minutes mins';
        } else {
          final hours = minutes ~/ 60;
          final mins = minutes % 60;
          realTimeDuration.value = '$hours hr $mins mins';
        }
      } else {
        realTimeDuration.value = '';
      }
    } else {
      realTimeDuration.value = '';
    }
  }

  /// Calculates remaining time and distance along the polyline
  void _updateRemainingInfo(
    List<LatLng> points,
    int currentIndex,
    String routeId,
  ) {
    if (currentIndex >= points.length - 1) {
      timeRemaining.value = 'Arrived';
      distanceRemaining.value = '0 m';
      return;
    }

    double remainingDistMeters = 0;
    for (int i = currentIndex; i < points.length - 1; i++) {
      remainingDistMeters += Geolocator.distanceBetween(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }

    // Estimate time remaining
    // total_duration * (remaining_dist / total_dist)
    final detail = routeDetails[routeId];
    if (detail != null) {
      final totalSec = double.tryParse(detail['durationValue']!) ?? 0;

      // Calculate total distance for reference
      double totalDist = 0;
      for (int i = 0; i < points.length - 1; i++) {
        totalDist += Geolocator.distanceBetween(
          points[i].latitude,
          points[i].longitude,
          points[i + 1].latitude,
          points[i + 1].longitude,
        );
      }

      if (totalDist > 0) {
        final remainingSec = (remainingDistMeters / totalDist) * totalSec;
        final minutes = (remainingSec / 60).round();
        if (minutes < 1) {
          timeRemaining.value = '< 1 min';
        } else if (minutes < 60) {
          timeRemaining.value = '$minutes mins';
        } else {
          final hours = minutes ~/ 60;
          final mins = minutes % 60;
          timeRemaining.value = '$hours hr $mins mins';
        }
      }

      if (remainingDistMeters < 1000) {
        distanceRemaining.value = '${remainingDistMeters.round()} m';
      } else {
        distanceRemaining.value =
            '${(remainingDistMeters / 1000).toStringAsFixed(1)} km';
      }
    }
  }

  void _notifyWrongRoute({BuildContext? context}) {
    final now = DateTime.now();
    if (_lastWrongRouteNotification == null ||
        now.difference(_lastWrongRouteNotification!) >
            _wrongRouteToastCooldown) {
      _lastWrongRouteNotification = now;
      if (context != null) {
        Fluttertoast.showToast(
          msg:
              AppStrings.youAreGoingTheWrongWayNoRouteAvailableToYourDestination(
                context,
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
  // Centers the view to show both start and end locations
  void _fitBoundsToRoutes([Set<Polyline>? source]) {
    final Set<Polyline> routes = source ?? polylines.toSet();
    if (googleMapController.value == null) return;

    LatLngBounds? bounds;

    // Helper function to expand bounds with a point
    void expandBounds(LatLng point) {
      if (bounds == null) {
        bounds = LatLngBounds(southwest: point, northeast: point);
      } else {
        bounds = LatLngBounds(
          southwest: LatLng(
            (point.latitude < bounds!.southwest.latitude)
                ? point.latitude
                : bounds!.southwest.latitude,
            (point.longitude < bounds!.southwest.longitude)
                ? point.longitude
                : bounds!.southwest.longitude,
          ),
          northeast: LatLng(
            (point.latitude > bounds!.northeast.latitude)
                ? point.latitude
                : bounds!.northeast.latitude,
            (point.longitude > bounds!.northeast.longitude)
                ? point.longitude
                : bounds!.northeast.longitude,
          ),
        );
      }
    }

    // Calculate bounds from all polyline points
    for (var polyline in routes) {
      if (polyline.points.isEmpty) continue;
      for (var point in polyline.points) {
        expandBounds(point);
      }
    }

    // Explicitly include pickup location in bounds
    if (pickupLocation.value != null) {
      expandBounds(pickupLocation.value!);
    }

    // Explicitly include destination location in bounds
    if (destinationLocation.value != null) {
      expandBounds(destinationLocation.value!);
    }

    // Also include location markers (pickup and destination) in bounds
    for (var marker in locationMarkers) {
      expandBounds(marker.position);
    }

    if (bounds != null &&
        pickupLocation.value != null &&
        destinationLocation.value != null) {
      // Add a small delay to ensure map is ready, then zoom to bounds
      Future.delayed(const Duration(milliseconds: 300), () {
        final controller = googleMapController.value;
        if (controller == null) return;

        try {
          // Calculate bearing from pickup to destination to orient map like Google Maps
          // Pickup should be at bottom, destination at top
          final bearing = Geolocator.bearingBetween(
            pickupLocation.value!.latitude,
            pickupLocation.value!.longitude,
            destinationLocation.value!.latitude,
            destinationLocation.value!.longitude,
          );

          // Calculate center point between pickup and destination
          final center = LatLng(
            (pickupLocation.value!.latitude +
                    destinationLocation.value!.latitude) /
                2,
            (pickupLocation.value!.longitude +
                    destinationLocation.value!.longitude) /
                2,
          );

          // Calculate distance to determine appropriate zoom
          final distance = Geolocator.distanceBetween(
            pickupLocation.value!.latitude,
            pickupLocation.value!.longitude,
            destinationLocation.value!.latitude,
            destinationLocation.value!.longitude,
          );

          // Calculate zoom based on distance (similar to Google Maps)
          double zoom = 14.0;
          if (distance > 50000) {
            zoom = 8.0;
          } else if (distance > 20000) {
            zoom = 9.0;
          } else if (distance > 10000) {
            zoom = 10.0;
          } else if (distance > 5000) {
            zoom = 11.0;
          } else if (distance > 2000) {
            zoom = 12.0;
          } else if (distance > 1000) {
            zoom = 13.0;
          } else if (distance > 500) {
            zoom = 14.0;
          } else {
            zoom = 15.0;
          }

          // Create camera position with bearing to orient pickup at bottom, destination at top
          // The bearing points from pickup to destination, so destination will be at top
          final cameraPosition = CameraPosition(
            target: center,
            zoom: zoom,
            bearing: bearing,
            tilt: 0.0, // No tilt for 2D view like Google Maps
          );

          controller.animateCamera(
            CameraUpdate.newCameraPosition(cameraPosition),
          );
        } catch (e) {
          debugPrint('Error fitting bounds with bearing: $e');
          // Fallback: try without bearing but with bounds
          try {
            final controller2 = googleMapController.value;
            if (controller2 == null) return;

            controller2.animateCamera(
              CameraUpdate.newLatLngBounds(bounds!, 150),
            );
          } catch (e2) {
            debugPrint('Error with fallback bounds: $e2');
            // Last resort: zoom to center of bounds
            final controller3 = googleMapController.value;
            if (controller3 == null) return;

            final center = LatLng(
              (bounds!.northeast.latitude + bounds!.southwest.latitude) / 2,
              (bounds!.northeast.longitude + bounds!.southwest.longitude) / 2,
            );
            try {
              controller3.animateCamera(CameraUpdate.newLatLngZoom(center, 14));
            } catch (e3) {
              debugPrint('Error with center zoom: $e3');
            }
          }
        }
      });
    } else if (bounds != null) {
      // If no pickup/destination, just fit bounds normally
      Future.delayed(const Duration(milliseconds: 300), () {
        final controller = googleMapController.value;
        if (controller == null) return;

        try {
          controller.animateCamera(CameraUpdate.newLatLngBounds(bounds!, 150));
        } catch (e) {
          debugPrint('Error fitting bounds: $e');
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
  @override
  void onInit() {
    super.onInit();
    loadCustomMarkerIcon();
    requestLocationPermission();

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

        log("📍 Updating SOS victim marker to $lat, $lng");

        final marker = Marker(
          markerId: const MarkerId('sos_victim_marker'),
          position: pos,
          icon: await getAssetBitmapDescriptor(AppImagesPng.sosVictimMarker),
          infoWindow: const InfoWindow(title: 'Victim Location'),
        );

        locationMarkers.removeWhere(
          (m) => m.markerId.value == 'sos_victim_marker',
        );
        locationMarkers.add(marker);
        locationMarkers.refresh();
      }
    }
  }

  @override
  void onClose() {
    // Stop navigation tracking
    stopNavigation();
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
