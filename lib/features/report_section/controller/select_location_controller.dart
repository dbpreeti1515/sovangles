import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/report_section/models/location_data.dart';

class SelectLocationController extends GetxController {
  final Dio dio = Dio();

  // ----------------------- Controllers -----------------------
  final TextEditingController searchController = TextEditingController();

  // ----------------------- Observables -----------------------
  final RxBool isLoading = false.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final Rx<LatLng> _initialPosition = Rx<LatLng>(LatLng(0, 0));

  LatLng? get userLocation => _userLocation.value;
  LatLng get initialPosition => _initialPosition.value;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // ----------------------- Google Place Predictions -----------------------
  final RxList<Prediction> predictions = <Prediction>[].obs;

  /// FETCH PREDICTIONS (Metro Only / Normal)
  Future<void> fetchPredictions(String input, {bool metroOnly = false}) async {
    if (input.isEmpty) {
      predictions.clear();
      return;
    }

    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json"
        "?input=$input"
        "&key=$apiKey"
        "&types=establishment"
        "&radius=50000";

    final response = await dio.get(url);

    if (response.statusCode == 200) {
      final list = response.data['predictions'] as List;

      final rawList = list.map((item) => Prediction.fromJson(item)).toList();

      // If NOT metro-only → return all results.
      if (!metroOnly) {
        predictions.value = rawList;
        return;
      }

      // ------------------------------
      // 🚇 STRICT METRO FILTERING
      // ------------------------------
      const keywords = [
        "metro",
        "subway",
        "underground",
        "metro station",
        "subway station",
        "train station",
        "railway station",
        "transit station",
        "tube station",
        "metro stop",
        "subway stop",

        // INDIA
        "delhi metro",
        "mumbai metro",
        "chennai metro",
        "kolkata metro",
        "bangalore metro",
        "jaipur metro",
      ];

      final filtered = rawList.where((p) {
        final desc = (p.description ?? "").toLowerCase();
        return keywords.any((k) => desc.contains(k));
      }).toList();

      predictions.value = filtered;
    }
  }

  // ------------------- Request location permission -----------------
  Future<LocationData?> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(
        msg: 'Please enable location services to continue.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return null;
    }

    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      return await _getCurrentLocation();
    } else if (status.isPermanentlyDenied) {
      Fluttertoast.showToast(
        msg: 'Please enable location permission from settings.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      openAppSettings();
    } else {
      Fluttertoast.showToast(
        msg: 'Location permission is required to show your position.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }

    return null;
  }

  // ------------------- Get Current Location -----------------
  Future<LocationData?> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);
      _userLocation.value = latLng;
      _initialPosition.value = latLng;

      final address = await _setCurrentAddress(latLng);
      if (address != null) {
        return LocationData(
          name: address,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Unable to fetch location. Please try again.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }

    return null;
  }

  // ------------------- Reverse Geocode -----------------
  Future<String?> _setCurrentAddress(LatLng position) async {
    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) return null;

    final place = placemarks.first;

    final address = [
      if (place.street != null && place.street!.isNotEmpty) place.street!,
      if (place.subLocality != null && place.subLocality!.isNotEmpty)
        place.subLocality!,
      if (place.locality != null && place.locality!.isNotEmpty) place.locality!,
    ].join(', ');

    if (address.isEmpty) return null;

    searchController.text = address;
    return address;
  }

  // ------------------- Get Place Details (Lat/Lng from place_id) -----------------
  Future<LocationData?> getPlaceDetails(String placeId) async {
    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      final url =
          "https://maps.googleapis.com/maps/api/place/details/json"
          "?place_id=$placeId"
          "&key=$apiKey"
          "&fields=geometry,name,formatted_address";

      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final result = response.data['result'];
        if (result != null) {
          final geometry = result['geometry'];
          final location = geometry?['location'];
          
          if (location != null) {
            return LocationData(
              name: result['name'] ?? result['formatted_address'] ?? '',
              latitude: location['lat']?.toDouble() ?? 0.0,
              longitude: location['lng']?.toDouble() ?? 0.0,
            );
          }
        }
      }
    } catch (e) {
      log("Error fetching place details: $e");
    }
    return null;
  }
}
