import 'dart:developer';
import 'package:geocoding/geocoding.dart';

Future<AddressResult> getAddressFromLatLng({
  required double? latitude,
  required double? longitude,
}) async {
  if (latitude == null || longitude == null) {
    return AddressResult(address: 'Unknown location', subAddress: '');
  }

  try {
    final placemarks = await placemarkFromCoordinates(latitude, longitude);
    if (placemarks.isEmpty) {
      return _fallbackAddress(latitude, longitude);
    }

    final place = placemarks.first;

    /// MAIN ADDRESS (Bold in UI)
    final address = place.street?.trim().isNotEmpty == true
        ? place.street!
        : place.name ?? 'Unknown address';

    /// SUB ADDRESS (Grey text in UI)
    final subAddressParts = [
      if (_isNotEmpty(place.locality)) place.locality!,
      if (_isNotEmpty(place.administrativeArea)) place.administrativeArea!,
      if (_isNotEmpty(place.postalCode)) place.postalCode!,
    ];

    return AddressResult(
      address: address,
      subAddress: subAddressParts.join(', '),
    );
  } catch (e) {
    log('Geocoding error: $e');
    return _fallbackAddress(latitude, longitude);
  }
}

AddressResult _fallbackAddress(double lat, double lng) {
  return AddressResult(
    address: '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
    subAddress: '',
  );
}

bool _isNotEmpty(String? value) => value != null && value.trim().isNotEmpty;

class AddressResult {
  final String address;
  final String subAddress;

  AddressResult({required this.address, required this.subAddress});
}
