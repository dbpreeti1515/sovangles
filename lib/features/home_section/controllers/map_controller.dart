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

class MapController extends GetxController {
  // ------------------- Google Map controller -----------------
  final Rx<GoogleMapController?> _googleMapController =
      Rx<GoogleMapController?>(null);
  final Dio dio = Dio();
  // ------------------- Text Editing Controllers -----------------
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final FocusNode pickupFocusNode = FocusNode();
  final FocusNode destinationFocusNode = FocusNode();

  // ------------------- Observable States -----------------
  final Rx<LatLng> _initialPosition = const LatLng(
    51.5074,
    -0.1278,
  ).obs; // Default: London
  final RxDouble _zoom = 15.0.obs;
  final RxBool _isLoading = false.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final RxBool _isRouteLoading = false.obs;
  final Rx<LatLng?> pickupLocation = Rx<LatLng?>(null);
  final Rx<LatLng?> destinationLocation = Rx<LatLng?>(null);
  final RxSet<Polyline> polylines = <Polyline>{}.obs;
  final RxSet<Marker> _locationMarkers = <Marker>{}.obs;
  final RxSet<Polyline> _incidentPolylines = <Polyline>{}.obs;
  final Map<String, List<LatLng>> _routePoints = {};
  final Map<String, Polyline> _basePolylines = {};
  final RxSet<Circle> _incidentCircles = <Circle>{}.obs;
  final RxString selectedRouteId = "".obs;

  // Rx variable to hold the custom icon
  Rx<BitmapDescriptor?> customIcon = Rx<BitmapDescriptor?>(null);

  // ------------------- Getters -----------------
  GoogleMapController? get mapController => _googleMapController.value;
  LatLng get initialPosition => _initialPosition.value;
  double get zoom => _zoom.value;
  bool get isLoading => _isLoading.value;
  LatLng? get userLocation => _userLocation.value;
  bool get isRouteLoading => _isRouteLoading.value;
  Set<Circle> get incidentCircles => _incidentCircles;
  Set<Marker> get locationMarkers => _locationMarkers;

  // ------------------- Lifecycle -----------------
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

  // ------------------- Request location permission -----------------
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      Fluttertoast.showToast(
        msg: 'Location permission is required to show your current position.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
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

      // ⭐ Reverse Geocode here
      await _setCurrentAddress(latLng);

      _ensurePickupDefaults(latLng);
    } catch (e) {
      print("Error: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  // ⭐ NEW METHOD
  Future<void> _setCurrentAddress(LatLng position) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      final place = placemarks.first;
      final address =
          "${place.street}, ${place.subLocality}, ${place.locality}";

      pickupController.text = address; // Pre-fill textfield 🎉
    }
  }

  // ------------------- Set map controller -----------------
  void setMapController(GoogleMapController controller) {
    _googleMapController.value = controller;
  }

  void onCameraMove(CameraPosition position) {
    _zoom.value = position.zoom;
    _updateIncidentCircleRadii();
  }

  // ------------------- Animate camera to user location -----------------
  Future<void> animateToUserLocation() async {
    if (_userLocation.value != null && _googleMapController.value != null) {
      await _googleMapController.value!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _userLocation.value!, zoom: _zoom.value),
        ),
      );
    }
  }

  // ------------------- Manual refresh -----------------
  Future<void> refreshLocation() async => _getCurrentLocation();

  // ------------------- Update locations -----------------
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

  // --------------------------------------------------------------------
  // 🔥 Fetch all possible routes using Directions API with "alternatives=true"
  // --------------------------------------------------------------------
  Future<void> getAllRoutes() async {
    if (pickupLocation.value == null ||
        destinationLocation.value == null ||
        pickupController.text.isEmpty ||
        destinationController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Missing Location",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    _isRouteLoading.value = true;

    try {
      final origin =
          "${pickupLocation.value!.latitude},${pickupLocation.value!.longitude}";
      final destination =
          "${destinationLocation.value!.latitude},${destinationLocation.value!.longitude}";
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

      final url =
          "https://maps.googleapis.com/maps/api/directions/json?"
          "origin=$origin&destination=$destination&alternatives=true&key=$apiKey";

      final response = await dio.get(url);
      final data = response.data;

      if (data['status'] != 'OK') {
        Fluttertoast.showToast(
          msg: data['status'],
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      final List routes = data['routes'];
      final Map<String, List<LatLng>> newRoutePoints = {};
      final Map<String, Polyline> newBasePolylines = {};

      // Different colors for routes
      final colors = [
        AppColors.blueText3,
        // Colors.green,
        // Colors.orange,
        // Colors.red,
        // Colors.purple,
      ];

      int colorIndex = 0;

      for (var route in routes) {
        final polylinePoints = route['overview_polyline']['points'];
        final decodedPoints = _decodePolyline(polylinePoints);
        final id = "route_$colorIndex";

        newRoutePoints[id] = decodedPoints;
        // newBasePolylines[id] = Polyline(
        //   polylineId: PolylineId(id),
        //   points: decodedPoints,
        //   width: 6,
        //   color: colors[colorIndex % colors.length],
        //   zIndex: 1,
        // );

        newBasePolylines[id] = Polyline(
          polylineId: PolylineId(id),
          points: decodedPoints,
          width: 6,
          color: Colors.grey,
          consumeTapEvents: true,
          onTap: () {
            selectedRouteId.value = id;
            _rebuildPolylineSet();
          },
        );

        colorIndex++;
      }

      if (selectedRouteId.value.isEmpty && newBasePolylines.isNotEmpty) {
        selectedRouteId.value = newBasePolylines.keys.first;
      }

      _routePoints
        ..clear()
        ..addAll(newRoutePoints);
      _basePolylines
        ..clear()
        ..addAll(newBasePolylines);
      _incidentPolylines.clear();
      _incidentCircles.clear();

      _rebuildPolylineSet();

      _fitBoundsToRoutes(_basePolylines.values.toSet());
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to fetch routes",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      _isRouteLoading.value = false;
    }
  }

  // void _rebuildPolylineSet() {
  //   polylines
  //     ..clear()
  //     ..addAll(_basePolylines.values)
  //     ..addAll(_incidentPolylines);
  //   polylines.refresh();
  // }

  void _rebuildPolylineSet() {
    final newPolylines = <Polyline>{};

    _basePolylines.forEach((id, route) {
      final isSelected = selectedRouteId.value == id;

      newPolylines.add(
        route.copyWith(
          colorParam: isSelected ? Colors.blue : Colors.grey,
          widthParam: isSelected ? 7 : 5,
          zIndexParam: isSelected ? 2 : 1,
        ),
      );
    });

    // keep incident highlights
    newPolylines.addAll(_incidentPolylines);

    polylines
      ..clear()
      ..addAll(newPolylines);
    polylines.refresh();
  }

  RoutePointHit? findNearestRoutePoint(
    LatLng tapPosition, {
    double thresholdInMeters = 40,
  }) {
    if (_routePoints.isEmpty) return null;

    RoutePointHit? closestHit;
    double minDistance = thresholdInMeters;

    _routePoints.forEach((polylineId, points) {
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

  void markRouteIncident(RoutePointHit hit) {
    final points = _routePoints[hit.polylineId];
    if (points == null || points.isEmpty) return;

    int startIndex = hit.pointIndex;
    int endIndex = hit.pointIndex;

    if (startIndex > 0) {
      startIndex -= 1;
    }

    if (endIndex < points.length - 1) {
      endIndex += 1;
    }

    if (startIndex == endIndex && points.length >= 2) {
      startIndex = (hit.pointIndex == 0) ? 0 : hit.pointIndex - 1;
      endIndex = (hit.pointIndex == points.length - 1)
          ? hit.pointIndex
          : hit.pointIndex + 1;
    }

    if (startIndex == endIndex) return;

    final highlightedSegment = points.sublist(startIndex, endIndex + 1);

    final highlightId =
        "incident_${hit.polylineId}_${hit.pointIndex}_${hit.point.latitude}_${hit.point.longitude}";

    _incidentPolylines.removeWhere(
      (polyline) => polyline.polylineId.value == highlightId,
    );

    _incidentPolylines.add(
      Polyline(
        polylineId: PolylineId(highlightId),
        points: highlightedSegment,
        width: 8,
        color: Colors.red,
        zIndex: 2,
      ),
    );

    // _addIncidentCircle(hit.point);

    _rebuildPolylineSet();
  }

  // --------------------------------------------------------------------
  // 📌 Decode polyline string into LatLng list
  // --------------------------------------------------------------------
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;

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

  // --------------------------------------------------------------------
  // 🗺️ Fit all routes inside map view
  // --------------------------------------------------------------------
  void _fitBoundsToRoutes([Set<Polyline>? source]) {
    final Set<Polyline> routes = source ?? polylines.toSet();
    if (routes.isEmpty) return;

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
      mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
    }
  }

  double _getIncidentCircleRadius(double zoomLevel) {
    if (zoomLevel >= 20) return 15;
    if (zoomLevel >= 18) return 20;
    if (zoomLevel >= 16) return 25;
    if (zoomLevel >= 14) return 35;
    if (zoomLevel >= 12) return 60;
    if (zoomLevel >= 10) return 90;
    return 160;
  }

  // ------------------- Load Custom Marker Icon -----------------
  Future<void> loadCustomMarkerIcon() async {
    try {
      final icon = await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(40, 40)),
        AppImagesPng.dangerImage,
      );
      customIcon.value = icon;
      print("Custom marker icon loaded successfully in MapController.");
    } catch (e) {
      print("Error loading custom marker icon: $e");
      customIcon.value = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueRed,
      );
    }
  }

  void addMarker(LatLng center) {
    final markerId = MarkerId(
      'marker_${center.latitude}_${center.longitude}_${DateTime.now().millisecondsSinceEpoch}',
    );
    _locationMarkers.add(
      Marker(
        markerId: markerId,
        position: center,
        icon:
            customIcon.value ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'Incident'),
      ),
    );
    _locationMarkers.refresh();
    mapController?.animateCamera(CameraUpdate.newLatLngZoom(center, 15));
  }

  // void _addIncidentCircle(LatLng center) {
  //   final circleId = CircleId(
  //     'incident_circle_${center.latitude}_${center.longitude}_${DateTime.now().millisecondsSinceEpoch}',
  //   );

  //   _incidentCircles.add(
  //     Circle(
  //       circleId: circleId,
  //       center: center,
  //       radius: _getIncidentCircleRadius(_zoom.value),
  //       strokeWidth: 1,
  //       strokeColor: AppColors.red.withAlpha((0.7 * 255).round()),
  //       fillColor: AppColors.red.withAlpha((0.2 * 255).round()),
  //     ),
  //   );
  //   _incidentCircles.refresh();
  // }

  void _updateIncidentCircleRadii() {
    if (_incidentCircles.isEmpty) return;

    final updatedRadius = _getIncidentCircleRadius(_zoom.value);
    final updatedCircles = _incidentCircles
        .map((circle) => circle.copyWith(radiusParam: updatedRadius))
        .toSet();

    _incidentCircles
      ..clear()
      ..addAll(updatedCircles);
    _incidentCircles.refresh();
  }

  void _fetchRoutesIfReady() {
    if (_isRouteLoading.value ||
        pickupLocation.value == null ||
        destinationLocation.value == null) {
      return;
    }
    getAllRoutes();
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

    _locationMarkers.removeWhere(
      (existing) => existing.markerId.value == markerId,
    );
    _locationMarkers
      ..add(marker)
      ..refresh();
  }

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
