import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:lottie/lottie.dart' hide Marker;
import 'package:sovangels/features/home_section/widgets/alert_bottomsheet.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/home_section/controllers/home_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeScreenController mapController = Get.put(HomeScreenController());
    final SosController sosController = Get.put(SosController());
    final LanguageController languageController =
        Get.find<LanguageController>();

    AppSizer sizer = AppSizer(context);

    String apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
    print("API Key: $apiKey");

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Obx(() {
            if (mapController.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            // Get current locale
            final currentLocale =
                languageController.appLocale.value.languageCode;
            return GoogleMap(
              onMapCreated: (controller) {
                mapController.setMapController(controller);
                print("Google Map reloaded with locale: $currentLocale");
              },
              initialCameraPosition: CameraPosition(
                target: mapController.initialPosition,
                zoom: mapController.zoom,
              ),
              webCameraControlPosition: WebCameraControlPosition.bottomLeft,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              zoomControlsEnabled: true,

              markers:
                  //  mapController.markers,
                  {
                    Marker(
                      markerId: const MarkerId('current_location'),
                      position:
                          mapController.userLocation ?? const LatLng(0, 0),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                    ),
                    Marker(
                      markerId: const MarkerId('destination_location'),
                      position: LatLng(22.6987, 75.8817),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueBlue,
                      ),
                    ),
                    Marker(
                      markerId: const MarkerId('pickup_location'),
                      position: LatLng(22.710403, 75.850994),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                    ),
                  },
              // polylines: {
              //   Polyline(
              //     polylineId: const PolylineId('defined_area'),
              //     points: [
              //       LatLng(22.719569, 75.857726),
              //       LatLng(22.710403, 75.850994),
              //       LatLng(22.700403, 75.840994),
              //       LatLng(22.690403, 75.860994),
              //     ],
              //     color: AppColors.grey1,
              //     width: 5,
              //   ),
              // },
              // polygons: {
              //   Polygon(
              //     polygonId: const PolygonId('defined_area'),
              //     points: [
              //       LatLng(22.719569, 75.857726),
              //       LatLng(22.710403, 75.850994),
              //       LatLng(22.700403, 75.840994),
              //       LatLng(22.690403, 75.860994),
              //     ],
              //     strokeColor: AppColors.redAlert,
              //     strokeWidth: 2,
              //     fillColor: AppColors.redAlert.withOpacity(0.3),
              //   ),
              // },
              circles: {
                Circle(
                  circleId: const CircleId('current_location'),
                  center: mapController.userLocation ?? const LatLng(0, 0),
                  radius: sizer.w(250),
                  strokeWidth: 1,
                  strokeColor: AppColors.redAlert,
                  fillColor: AppColors.redAlert.withAlpha((.2 * 255).round()),
                ),
                Circle(
                  circleId: const CircleId('destination_location'),
                  center: LatLng(22.6987, 75.8817),
                  radius: sizer.w(450),
                  strokeWidth: 1,
                  strokeColor: AppColors.mapPurpleAlert,
                  fillColor: AppColors.mapPurpleAlert.withAlpha(
                    (.25 * 255).round(),
                  ),
                ),
                Circle(
                  circleId: const CircleId('pickup_location'),
                  center: LatLng(22.710403, 75.850994),
                  radius: sizer.w(750),
                  strokeWidth: 1,
                  strokeColor: AppColors.redAlert,
                  fillColor: AppColors.redAlert.withAlpha((.2 * 255).round()),
                ),
              },
            );
          }),
          _buildFloatingControls(sizer, mapController, context, sosController),
        ],
      ),
    );
  }

  Widget _buildFloatingControls(
    AppSizer sizer,
    HomeScreenController mapController,
    BuildContext context,
    SosController sosController,
  ) {
    return SafeArea(
      child: Column(
        children: [
          _buildLocationInfo(sizer, mapController, context, sosController),
          Spacer(),
          _buildBottomControls(sizer, mapController, context),
        ],
      ),
    );
  }

  Widget _buildLocationInfo(
    AppSizer sizer,
    HomeScreenController mapController,
    BuildContext context,
    SosController sosController,
  ) {
    return Obx(() {
      return Padding(
        padding: EdgeInsets.all(sizer.w(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            mapController.isSearchLocation.value
                ? Container(
                    width: double.infinity,
                    height: sizer.h(150),
                    alignment: Alignment.center,
                    padding: EdgeInsets.all(sizer.w(25)),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(sizer.w(7)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withAlpha((.1 * 255).round()),
                          blurRadius: sizer.w(6),
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.radio_button_unchecked,
                              color: AppColors.black1.withAlpha(
                                (.8 * 255).round(),
                              ),
                              size: sizer.w(20),
                            ),
                            // Dotted line
                            SizedBox(
                              height: sizer.h(40),
                              child: CustomPaint(
                                painter: DashedBorderPainter(
                                  color: AppColors.greyText,
                                  strokeWidth: sizer.w(2),
                                  dashWidth: sizer.w(5),
                                  dashSpace: sizer.w(5),
                                  radius: sizer.w(5),
                                ),
                              ),
                            ),
                            // End pin
                            SvgPicture.asset(
                              AppSvgs.routeLocation,
                              width: sizer.w(20),
                              height: sizer.h(20),
                            ),
                          ],
                        ),
                        SizedBox(width: sizer.w(3)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: sizer.h(35),
                                child: GooglePlaceAutoCompleteTextField(
                                  textEditingController:
                                      mapController.pickupController,
                                  googleAPIKey:
                                      dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                                  inputDecoration: InputDecoration(
                                    hintText: AppStrings.yourLocation(context),
                                    alignLabelWithHint: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    prefix: SizedBox(width: sizer.w(10)),
                                  ),
                                  debounceTime: 400,
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (dynamic prediction) {
                                        final lat = double.parse(
                                          prediction.lat!,
                                        );
                                        final lng = double.parse(
                                          prediction.lng!,
                                        );
                                        mapController.setPickupLocation(
                                          LatLng(lat, lng),
                                        );
                                      },
                                  itemClick: (dynamic prediction) {
                                    mapController.pickupController.text =
                                        prediction.description!;
                                  },
                                ),
                              ),
                              SizedBox(height: sizer.h(10)),
                              Divider(
                                color: Colors.grey.shade300,
                                thickness: sizer.w(2),
                                height: sizer.h(3),
                              ),
                              SizedBox(height: sizer.h(10)),
                              SizedBox(
                                height: sizer.h(35),
                                child: GooglePlaceAutoCompleteTextField(
                                  textEditingController:
                                      mapController.destinationController,
                                  googleAPIKey:
                                      dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                                  inputDecoration: InputDecoration(
                                    hintText: "Destination",
                                    alignLabelWithHint: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    prefix: SizedBox(width: sizer.w(10)),
                                  ),
                                  debounceTime: 400,
                                  isCrossBtnShown: true,
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (dynamic prediction) {
                                        // <-- dynamic here
                                        final lat = double.parse(
                                          prediction.lat!,
                                        );
                                        final lng = double.parse(
                                          prediction.lng!,
                                        );
                                        mapController.setDestinationLocation(
                                          LatLng(lat, lng),
                                        );
                                      },
                                  itemClick: (dynamic prediction) {
                                    // <-- dynamic here
                                    mapController.destinationController.text =
                                        prediction.description!;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      mapController.isSearchLocation.value = true;
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(sizer.w(16)),
                      decoration: BoxDecoration(
                        color: AppColors.white.withAlpha((0.95 * 255).round()),
                        borderRadius: BorderRadius.circular(sizer.w(12)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withAlpha(
                              (0.1 * 255).round(),
                            ),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: AppColors.primary,
                            size: sizer.w(20),
                          ),
                          SizedBox(width: sizer.w(12)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text: 'Where to?',
                                  fontSize: sizer.w(14),
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                          SvgPicture.asset(
                            AppSvgs.microphoneIcon,
                            width: sizer.w(20),
                            height: sizer.h(20),
                          ),
                        ],
                      ),
                    ),
                  ),
            SizedBox(height: sizer.h(16)),
            Padding(
              padding: EdgeInsets.only(bottom: sizer.h(16), right: sizer.w(16)),
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return SizeTransition(
                              sizeFactor: Tween<double>(
                                begin: 8.0,
                                end: 1.0,
                              ).animate(animation),
                              axis: Axis.vertical,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                      child:
                          sosController.isSnackBarActive.value ||
                              mapController.isSearchLocation.value
                          ? const SizedBox.shrink()
                          : _buildEmergencyButton(sizer, context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBottomControls(
    AppSizer sizer,
    HomeScreenController mapController,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.all(sizer.w(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildMapControlButton(
                sizer,
                Icons.my_location,
                AppStrings.myLocation(context),
                () => mapController.animateToUserLocation(),
              ),
              SizedBox(width: sizer.w(12)),
              _buildMapControlButton(
                sizer,
                Icons.refresh,
                'Refresh',
                () => mapController.refreshLocation(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(AppSizer sizer, BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => alertBottomsheet(context),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sizer.w(8),
          vertical: sizer.h(5),
        ),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(sizer.w(5)),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withValues(alpha: 0.7),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: sizer.w(2),
                vertical: sizer.h(2),
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(sizer.w(5)),
              ),
              child: Lottie.asset(
                AppJsonImage.nearbyAlerts,
                width: sizer.w(30),
                height: sizer.h(30),
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: sizer.w(8)),
            AppText(
              text: AppStrings.nearbyAlerts(context),
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControlButton(
    AppSizer sizer,
    IconData icon,
    String tooltip,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: sizer.w(40),
        height: sizer.h(40),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(sizer.w(8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: sizer.w(20)),
      ),
    );
  }
}
