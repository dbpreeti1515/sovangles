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
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/report_section/models/location_data.dart';

class SelectLocationController extends GetxController {
  final Dio dio;

  SelectLocationController({Dio? dio}) : dio = dio ?? Dio();

  // ---------------- Controllers ----------------
  final TextEditingController searchController = TextEditingController();

  // ---------------- Observables ----------------
  final RxBool isLoading = false.obs;
  final Rx<LatLng?> _userLocation = Rx<LatLng?>(null);
  final Rx<LatLng> _initialPosition = Rx<LatLng>(const LatLng(0, 0));
  final RxList<Prediction> predictions = <Prediction>[].obs;
  final RxList<String> currentCountries = <String>[].obs;

  LatLng? get userLocation => _userLocation.value;
  LatLng get initialPosition => _initialPosition.value;

  @override
  void onInit() {
    super.onInit();
    _syncWithMapController();
  }

  void _syncWithMapController() {
    if (Get.isRegistered<MapController>()) {
      final mapCtrl = Get.find<MapController>();
      if (mapCtrl.currentCountries.isNotEmpty) {
        currentCountries.value = List<String>.from(mapCtrl.currentCountries);
        log(
          "Synced current countries from MapController: ${currentCountries.join(', ')}",
        );
      }
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  @visibleForTesting
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @visibleForTesting
  Future<PermissionStatus> requestLocationPermissionStatus() {
    return Permission.locationWhenInUse.request();
  }

  @visibleForTesting
  Future<Position> getCurrentPosition() {
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @visibleForTesting
  Future<List<Placemark>> getPlacemarks(double lat, double lng) {
    return placemarkFromCoordinates(lat, lng);
  }

  @visibleForTesting
  Future<bool> openSettings() {
    return openAppSettings();
  }

  @visibleForTesting
  String? getApiKey() {
    return dotenv.env['GOOGLE_MAPS_API_KEY'];
  }

  Future<void> fetchPredictions(String input, {bool metroOnly = false}) async {
    if (input.isEmpty) {
      predictions.clear();
      return;
    }

    try {
      final apiKey = getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        log('Google Maps API key missing');
        return;
      }

      final String countryFilter = currentCountries.isNotEmpty
          ? "&components=country:${currentCountries.join('|country:')}"
          : "";

      final String url = metroOnly
          // 🚇 METRO / TRANSIT STATIONS ONLY
          ? "https://maps.googleapis.com/maps/api/place/autocomplete/json"
                "?input=$input"
                "&key=$apiKey"
                "&types=transit_station"
                "&keyword=metro"
                "$countryFilter"
          // 🌍 GENERAL PLACES
          : "https://maps.googleapis.com/maps/api/place/autocomplete/json"
                "?input=$input"
                "&key=$apiKey"
                "&types=geocode|establishment"
                "$countryFilter";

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
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      showToast('Please enable location services.');
      return null;
    }

    final status = await requestLocationPermissionStatus();
    if (status.isGranted) {
      return await _getCurrentLocation();
    } else if (status.isPermanentlyDenied) {
      showToast('Enable location permission from settings.');
      openSettings();
    } else {
      showToast('Location permission is required.');
    }
    return null;
  }

  Future<LocationData?> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await getCurrentPosition();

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
      showToast('Unable to fetch location.');
    } finally {
      isLoading.value = false;
    }
    return null;
  }

  Future<String?> _reverseGeocode(LatLng position) async {
    try {
      final placemarks = await getPlacemarks(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) return null;

      final place = placemarks.first;

      // Update current country if found
      if (place.isoCountryCode != null && place.isoCountryCode!.isNotEmpty) {
        if (!currentCountries.contains(place.isoCountryCode!)) {
          currentCountries.add(place.isoCountryCode!);
          log("Added new country to filter: ${place.isoCountryCode}");
        }
      }

      final address = [
        if (place.street?.isNotEmpty == true) place.street!,
        if (place.subLocality?.isNotEmpty == true) place.subLocality!,
        if (place.locality?.isNotEmpty == true) place.locality!,
      ].join(', ');

      if (address.isNotEmpty) {
        searchController.text = address;
        return address;
      }
    } catch (e) {
      log('Error reverse geocoding: $e');
    }
    return null;
  }

  Future<LocationData?> getPlaceDetails(String placeId) async {
    try {
      final apiKey = getApiKey();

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
