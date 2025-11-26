import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';

class SosController extends GetxController {
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;
  final isSnackBarActive = false.obs;
  final isLoading = false.obs;

  final RxInt _emergencyCount = 0.obs;
  final RxInt _nearbyUsersCount = 12.obs;
  final RxInt _emergencyContactsCount = 3.obs;
  final RxInt _emergencyTime = 30.obs;

  final Rx<Position?> _userPosition = Rx<Position?>(null);

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;

  Future<bool> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(
        msg: 'Please enable location services to continue.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      Fluttertoast.showToast(
        msg: 'Location permission is required to continue.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      Fluttertoast.showToast(
        msg: 'Please enable location permission from settings.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return false;
    }

    return true;
  }

  Future<Position?> _getCurrentLocation() async {
    final hasPermission = await requestLocationPermission();
    if (!hasPermission) return null;

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    _userPosition.value = position;
    return position;
  }

  Future<void> shareCurrentLocationToWhatsApp() async {
    try {
      isLoading.value = true;

      final location = await _getCurrentLocation();
      if (location == null) {
        Fluttertoast.showToast(
          msg: 'Unable to fetch current location. Please try again.',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        return;
      }

      final mapsUrl =
          //'https://www.google.com/maps?q=${location.latitude},${location.longitude}';
      'https://sovangels.com//map_screen?/q=${location.latitude},${location.longitude}';

      final message = 'My current location: $mapsUrl';
      await Share.share(message, subject: 'My current location');

    //https://gasta.ie/profile_details_screen?serviceId=${widget.serviceId}&jobId=${widget.jobId}&userId=${FirebaseAuth.instance.currentUser?.uid}

    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Unable to share your location. Please try again.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
