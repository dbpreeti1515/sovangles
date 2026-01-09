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

  // ---------------- Controllers ----------------
  final TextEditingController searchController = TextEditingController();

  // ---------------- Observables ----------------
  final RxBool isLoading = false.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final Rx<LatLng> _initialPosition = Rx<LatLng>(const LatLng(0, 0));
  final RxList<Prediction> predictions = <Prediction>[].obs;

  LatLng? get userLocation => _userLocation.value;
  LatLng get initialPosition => _initialPosition.value;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchPredictions(String input, {bool metroOnly = false}) async {
    if (input.isEmpty) {
      predictions.clear();
      return;
    }

    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        log('Google Maps API key missing');
        return;
      }

      final String url = metroOnly
          // 🚇 METRO / TRANSIT STATIONS ONLY
          ? "https://maps.googleapis.com/maps/api/place/autocomplete/json"
                "?input=$input"
                "&key=$apiKey"
                "&types=transit_station"
                "&keyword=metro"
                "&components=country:in"
          // 🌍 GENERAL PLACES
          : "https://maps.googleapis.com/maps/api/place/autocomplete/json"
                "?input=$input"
                "&key=$apiKey"
                "&types=geocode|establishment";

      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final list = response.data['predictions'] as List;
        predictions.value = list.map((e) => Prediction.fromJson(e)).toList();
      } else {
        predictions.clear();
      }
    } catch (e) {
      log('Error fetching predictions: $e');
      predictions.clear();
    }
  }

  Future<LocationData?> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(msg: 'Please enable location services.');
      return null;
    }

    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      return await _getCurrentLocation();
    } else if (status.isPermanentlyDenied) {
      Fluttertoast.showToast(msg: 'Enable location permission from settings.');
      openAppSettings();
    } else {
      Fluttertoast.showToast(msg: 'Location permission is required.');
    }
    return null;
  }

  Future<LocationData?> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);
      _userLocation.value = latLng;
      _initialPosition.value = latLng;

      final address = await _reverseGeocode(latLng);
      if (address != null) {
        return LocationData(
          name: address,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Unable to fetch location.');
    } finally {
      isLoading.value = false;
    }
    return null;
  }

  Future<String?> _reverseGeocode(LatLng position) async {
    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) return null;

    final place = placemarks.first;
    final address = [
      if (place.street?.isNotEmpty == true) place.street!,
      if (place.subLocality?.isNotEmpty == true) place.subLocality!,
      if (place.locality?.isNotEmpty == true) place.locality!,
    ].join(', ');

    if (address.isNotEmpty) {
      searchController.text = address;
      return address;
    }
    return null;
  }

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
        final location = result?['geometry']?['location'];

        if (location != null) {
          return LocationData(
            name: result['name'] ?? result['formatted_address'] ?? '',
            latitude: location['lat']?.toDouble() ?? 0.0,
            longitude: location['lng']?.toDouble() ?? 0.0,
          );
        }
      }
    } catch (e) {
      log('Error fetching place details: $e');
    }
    return null;
  }

  Future<void> fetchNearbyMetros() async {
    try {
      isLoading.value = true;
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${position.latitude},${position.longitude}"
          "&radius=5000"
          "&type=transit_station"
          "&keyword=metro"
          "&key=$apiKey";

      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final results = response.data['results'] as List;
        predictions.value = results.map((e) {
          return Prediction(
            placeId: e['place_id'],
            description: e['vicinity'],
            structuredFormatting: StructuredFormatting(
              mainText: e['name'],
              secondaryText: e['vicinity'],
            ),
          );
        }).toList();
      }
    } catch (e) {
      log('Error fetching nearby metros: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
