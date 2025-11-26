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

  // ----------------------- Google Map -----------------------
  final RxList<Prediction> predictions = <Prediction>[].obs;

  Future<void> fetchPredictions(String input) async {
    if (input.isEmpty) {
      predictions.clear();
      return;
    }

    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json"
        "?input=$input"
        "&types=subway_station"
        "&keyword=metro|subway|underground"
        "&key=$apiKey";

    final response = await dio.get(url);

    if (response.statusCode == 200) {
      final list = response.data['predictions'] as List;
      predictions.value = list
          .map((item) => Prediction.fromJson(item))
          .toList();
    }
  }

  // ----------------------- Methods -----------------------

  // ------------------- Request location permission -----------------
  Future<String?> requestLocationPermission() async {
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

  Future<String?> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);
      _userLocation.value = latLng;
      _initialPosition.value = latLng;

      // ⭐ Reverse Geocode here
      return await _setCurrentAddress(latLng);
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

  Future<String?> _setCurrentAddress(LatLng position) async {
    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) {
      return null;
    }

    final place = placemarks.first;
    final street = place.street?.trim();
    final subLocality = place.subLocality?.trim();
    final locality = place.locality?.trim();

    final address = [
      if (street != null && street.isNotEmpty) street,
      if (subLocality != null && subLocality.isNotEmpty) subLocality,
      if (locality != null && locality.isNotEmpty) locality,
    ].join(', ');

    if (address.isEmpty) {
      return null;
    }

    searchController.text = address;
    return address;
  }
}
