import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class MapController extends GetxController {
  // ------------------- Google Map controller -----------------
  final Rx<GoogleMapController?> _googleMapController =
      Rx<GoogleMapController?>(null);
  final Dio dio = Dio();
  // ------------------- Text Editing Controllers -----------------
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();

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

  // ------------------- Getters -----------------
  GoogleMapController? get mapController => _googleMapController.value;
  LatLng get initialPosition => _initialPosition.value;
  double get zoom => _zoom.value;
  bool get isLoading => _isLoading.value;
  LatLng? get userLocation => _userLocation.value;
  bool get isRouteLoading => _isRouteLoading.value;

  // ------------------- Lifecycle -----------------
  @override
  void onInit() {
    super.onInit();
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
        'Location permission is required to show your current position.',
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

      await animateToUserLocation();
    } catch (e) {
      print("Error fetching location: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  // ------------------- Set map controller -----------------
  void setMapController(GoogleMapController controller) {
    _googleMapController.value = controller;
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
  void setPickupLocation(LatLng pos) => pickupLocation.value = pos;
  void setDestinationLocation(LatLng pos) => destinationLocation.value = pos;

  // --------------------------------------------------------------------
  // 🔥 Fetch all possible routes using Directions API with "alternatives=true"
  // --------------------------------------------------------------------
  Future<void> getAllRoutes() async {
    if (pickupLocation.value == null || destinationLocation.value == null) {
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
      Get.snackbar("Error", data['status']);
      return;
    }

    final List routes = data['routes'];
    final Set<Polyline> updatedPolylines = {};

    // Different colors for routes
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
    ];

    int colorIndex = 0;

    for (var route in routes) {
      final polylinePoints = route['overview_polyline']['points'];
      final decodedPoints = _decodePolyline(polylinePoints);

      updatedPolylines.add(
        Polyline(
          polylineId: PolylineId("route_$colorIndex"),
          points: decodedPoints,
          width: 6,
          color: colors[colorIndex % colors.length],
        ),
      );

      colorIndex++;
    }

    polylines
      ..clear()
      ..addAll(updatedPolylines);
    polylines.refresh();

    _fitBoundsToRoutes(updatedPolylines);
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch routes");
    } finally {
      _isRouteLoading.value = false;
    }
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
}
