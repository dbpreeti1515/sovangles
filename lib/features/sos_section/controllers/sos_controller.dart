import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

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
          'https://www.google.com/maps?q=${location.latitude},${location.longitude}';

      final message = 'My current location: $mapsUrl';
      await Share.share(
        message,
        subject: 'My current location',
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Unable to share your location. Please try again.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  void cancelSOSAlert(BuildContext context, {VoidCallback? onTapYes}) {
    AppSizer sizer = AppSizer(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(sizer.w(20)),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(CupertinoIcons.xmark_circle),
                  ),
                ),
                AppText(
                  textAlign: TextAlign.center,
                  text: AppStrings.iAmSafeDescription(context),
                  fontSize: sizer.w(16),
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: sizer.h(20)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ReusableButton(
                        onTap: () => context.pop(),
                        height: sizer.h(44),
                        text: AppStrings.no(context),
                        textColor: AppColors.shelterBlack,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(8),
                        borderColor: AppColors.locaionWhite,
                        buttonColor: AppColors.white2,
                      ),
                    ),
                    SizedBox(width: sizer.w(12)),
                    Expanded(
                      child: ReusableButton(
                        onTap: onTapYes,
                        height: sizer.h(44),
                        text: AppStrings.yes(context),
                        textColor: AppColors.white,
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(8),
                        borderColor: AppColors.goldenAmber,
                        buttonColor: AppColors.goldenAmber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
