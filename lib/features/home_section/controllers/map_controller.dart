import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';

class MapController extends GetxController {
  // --------------Instance Variables --------------
  final Dio dio = Dio();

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

  final Map<String, List<LatLng>> routePoints =
      {}; // Map of route IDs to their decoded coordinate points
  final Map<String, Polyline> basePolylines =
      {}; // Map of route IDs to their base polyline objects

  // ******************************** Helper Methods ********************************

  // location permission
  Future<void> _requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        await _getCurrentLocation();
      } else {
        Fluttertoast.showToast(
          msg: 'Location permission is required to show your current position.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      Fluttertoast.showToast(
        msg: 'Failed to request location permission.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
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
      // _initialPosition.value = latLng;

      await _setCurrentAddress(latLng); // for prefilled location

      // Set pickup location if not already set
      _ensurePickupDefaults(latLng);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      Fluttertoast.showToast(
        msg: 'Failed to get current location. Please try again.',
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
          CameraPosition(target: userLocation.value!, zoom: zoom.value),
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

  // -------------------------- Route Management --------------------------

  // get all possible routes
  Future<void> getAllRoutes() async {
    if (pickupLocation.value == null ||
        destinationLocation.value == null ||
        pickupController.text.isEmpty ||
        destinationController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please select both pickup and destination locations.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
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
        Fluttertoast.showToast(
          msg: 'No routes found between the selected locations.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      // Process routes
      final Map<String, List<LatLng>> newRoutePoints = {};
      final Map<String, Polyline> newBasePolylines = {};

      int colorIndex = 0;

      for (var route in routes) {
        final polylinePoints = route['overview_polyline']?['points'];
        if (polylinePoints == null) continue;

        final decodedPoints = _decodePolyline(polylinePoints);
        if (decodedPoints.isEmpty) continue;

        final id = 'route_$colorIndex';
        newRoutePoints[id] = decodedPoints;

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
      incidentPolylines.clear();
      incidentCircles.clear();

      _rebuildPolylineSet();
      _fitBoundsToRoutes(basePolylines.values.toSet());
    } catch (e) {
      debugPrint('Error fetching routes: $e');
      Fluttertoast.showToast(
        msg:
            'Failed to fetch routes. Please check your connection and try again.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isRouteLoading.value = false;
    }
  }

  // select a route from the available alternatives
  void selectRoute(String routeId) {
    if (!basePolylines.containsKey(routeId)) return;
    selectedRouteId.value = routeId;
    _rebuildPolylineSet();
  }

  // check if a route is currently selected
  bool isRouteSelected(String routeId) => selectedRouteId.value == routeId;

  // change color of selected route
  void _rebuildPolylineSet() {
    final newPolylines = <Polyline>{};

    basePolylines.forEach((id, route) {
      final isSelected = selectedRouteId.value == id;

      newPolylines.add(
        route.copyWith(
          colorParam: isSelected ? Colors.blue : Colors.grey,
          widthParam: isSelected ? 7 : 5,
          zIndexParam: isSelected ? 2 : 1,
        ),
      );
    });

    // add incident highlight polylines
    newPolylines.addAll(incidentPolylines);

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

  // ******************************** Incident Management ********************************
  // The threshold defaults to 60m to make tapping easier on high-density routes.
  RoutePointHit? findNearestRoutePoint(
    LatLng tapPosition, {
    double thresholdInMeters = 60,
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

    // remove blue edge and convert into red edge
    incidentPolylines.removeWhere(
      (polyline) => polyline.polylineId.value == highlightId,
    );
    incidentPolylines.add(
      Polyline(
        polylineId: PolylineId(highlightId),
        points: highlightedSegment,
        width: 8,
        color: Colors.red,
        zIndex: 2,
      ),
    );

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

  // ********************************* Custom marker ********************************
  /// Loads the custom marker icon from assets
  Future<void> loadCustomMarkerIcon() async {
    try {
      final icon = await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(40, 40)),
        AppImagesPng.dangerImage,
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
  // fit camera bounds to show all routes
  void _fitBoundsToRoutes([Set<Polyline>? source]) {
    final Set<Polyline> routes = source ?? polylines.toSet();
    if (routes.isEmpty || googleMapController.value == null) return;

    LatLngBounds? bounds;

    for (var polyline in routes) {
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

    if (bounds != null) {
      try {
        googleMapController.value?.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 60),
        );
      } catch (e) {
        debugPrint('Error fitting bounds: $e');
      }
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
    _requestLocationPermission();
  }

  @override
  void onClose() {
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
