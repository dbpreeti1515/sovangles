import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/features/report_section/models/location_data.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';

class SelectLocationOnMapController extends GetxController {
  // Google Maps Controller
  final Rx<GoogleMapController?> googleMapController = Rx<GoogleMapController?>(
    null,
  );

  // Observable States
  final RxBool isLoading = false.obs;
  final RxBool isGeocoding = false.obs;
  final Rx<LatLng?> selectedLocation = Rx<LatLng?>(null);
  final RxString selectedAddress = ''.obs;
  final Rx<LatLng?> userLocation = Rx<LatLng?>(null);
  final RxSet<Marker> markers = <Marker>{}.obs;

  final RxBool isLocationInCountry = true.obs;
  final MapController mapController = Get.find<MapController>();

  // Default location (fallback if user location unavailable)
  static const LatLng defaultLocation = LatLng(28.6139, 77.2090);

  @override
  void onInit() {
    super.onInit();
    _requestLocationPermission();
  }

  @override
  void onClose() {
    googleMapController.value?.dispose();
    super.onClose();
  }

  // Set Google Maps Controller
  void setMapController(GoogleMapController controller) {
    googleMapController.value = controller;
    // Align camera to already-fetched user location on creation.
    if (userLocation.value != null) {
      moveCameraToLocation(userLocation.value!);
    }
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
  Future<LocationPermission> checkGeolocatorPermission() {
    return Geolocator.checkPermission();
  }

  @visibleForTesting
  Future<LocationPermission> requestGeolocatorPermission() {
    return Geolocator.requestPermission();
  }

  @visibleForTesting
  Future<void> animateMapCamera(CameraUpdate update) async {
    await googleMapController.value?.animateCamera(update);
  }

  // Request location permission and get current location
  Future<void> _requestLocationPermission() async {
    try {
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (Get.context != null) {
          showToast(
            AppStrings.pleaseEnableLocationServicesToContinue(Get.context!),
          );
        } else {
          showToast('Please enable location services to continue.');
        }
        _setInitialLocation(defaultLocation);
        return;
      }

      final status = await requestLocationPermissionStatus();
      if (status.isGranted) {
        await _getCurrentLocation();
      } else if (status.isPermanentlyDenied) {
        if (Get.context != null) {
          showToast(
            AppStrings.pleaseEnableLocationPermissionFromSettings(Get.context!),
          );
        } else {
          showToast('Please enable location permission from settings.');
        }
        _setInitialLocation(defaultLocation);
      } else {
        if (Get.context != null) {
          showToast(AppStrings.locationPermissionRequired(Get.context!));
        } else {
          showToast('Location permission is required.');
        }
        _setInitialLocation(defaultLocation);
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      _setInitialLocation(defaultLocation);
    }
  }

  // Get current location
  Future<void> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final position = await getCurrentPosition();

      final latLng = LatLng(position.latitude, position.longitude);
      _setInitialLocation(latLng);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      if (Get.context != null) {
        showToast(AppStrings.failedToGetCurrentLocation(Get.context!));
      } else {
        showToast('Failed to get current location.');
      }
      _setInitialLocation(defaultLocation);
    } finally {
      isLoading.value = false;
    }
  }

  // Set initial location (fallback)
  void _setInitialLocation(LatLng location) {
    userLocation.value = location;
    _updateSelectedLocation(location);
    _reverseGeocode(location);
    moveCameraToLocation(location);
  }

  // Move camera to a specific location
  Future<void> moveCameraToLocation(LatLng location) async {
    if (googleMapController.value != null) {
      await animateMapCamera(CameraUpdate.newLatLngZoom(location, 15.0));
    }
  }

  /// 📍 Public method for "My Location" button
  Future<void> moveToCurrentLocation() async {
    try {
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (Get.context != null) {
          showToast(
            AppStrings.pleaseEnableLocationServicesToContinue(Get.context!),
          );
        } else {
          showToast('Please enable location services to continue.');
        }
        return;
      }

      LocationPermission permission = await checkGeolocatorPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestGeolocatorPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (Get.context != null) {
          showToast(
            AppStrings.pleaseEnableLocationPermissionFromSettings(Get.context!),
          );
        } else {
          showToast('Please enable location permission from settings.');
        }
        return;
      }

      isLoading.value = true;

      final position = await getCurrentPosition();

      final latLng = LatLng(position.latitude, position.longitude);

      // 🔥 Reuse existing logic
      _setInitialLocation(latLng);
    } catch (e) {
      debugPrint('Error moving to current location: $e');
      if (Get.context != null) {
        showToast(AppStrings.failedToGetCurrentLocation(Get.context!));
      } else {
        showToast('Failed to get current location.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Update selection when camera target changes
  void onCameraMove(CameraPosition position) {
    _updateSelectedLocation(position.target);
  }

  // Perform reverse geocoding when camera stops
  Future<void> onCameraIdle() async {
    final location = selectedLocation.value;
    if (location == null) return;
    await _reverseGeocode(location);
  }

  void _updateSelectedLocation(LatLng location) {
    selectedLocation.value = location;
  }

  // Reverse geocode to get address from coordinates
  Future<void> _reverseGeocode(LatLng location) async {
    try {
      isGeocoding.value = true;
      selectedAddress.value = '';

      final placemarks = await getPlacemarks(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final addressParts = <String>[];

        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        selectedAddress.value = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Unknown Location';

        // Validate country
        if (place.isoCountryCode != null &&
            place.isoCountryCode!.isNotEmpty &&
            mapController.currentCountries.isNotEmpty) {
          isLocationInCountry.value = mapController.currentCountries.contains(
            place.isoCountryCode,
          );

          if (!isLocationInCountry.value) {
            showToast('Please select a location within your current country');
          }
        } else {
          isLocationInCountry.value = true;
        }
      } else {
        selectedAddress.value = 'Unknown Location';
        isLocationInCountry.value = true;
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
      selectedAddress.value = 'Unable to get address';
      showToast('Failed to get address for selected location');
    } finally {
      isGeocoding.value = false;
    }
  }

  // Confirm location and return LocationData
  LocationData? confirmLocation() {
    if (selectedLocation.value != null && selectedAddress.value.isNotEmpty) {
      return LocationData(
        name: selectedAddress.value,
        latitude: selectedLocation.value!.latitude,
        longitude: selectedLocation.value!.longitude,
      );
    }
    return null;
  }

  // Check if location is selected and in valid country
  bool get hasSelectedLocation =>
      selectedLocation.value != null &&
      selectedAddress.value.isNotEmpty &&
      isLocationInCountry.value;
}
