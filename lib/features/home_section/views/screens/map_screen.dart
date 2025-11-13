import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MapController mapController = Get.put(MapController());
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
            return GestureDetector(
              onTap: () {
                // --------------Open a Bottom Sheet to select the location--------------
              },
              child: GoogleMap(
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
                zoomControlsEnabled: true,
                polylines: {
                  Polyline(
                    polylineId: const PolylineId('defined_area'),
                    points: [
                      LatLng(22.719569, 75.857726),
                      LatLng(22.710403, 75.850994),
                      LatLng(22.700403, 75.840994),
                      LatLng(22.690403, 75.860994), // Vishnupuri (end)
                    ],
                    color: AppColors.goldenAmber,
                    width: 5,
                  ),
                },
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
                // circles: {
                //   Circle(
                //     circleId: const CircleId('current_location'),
                //     center: mapController.userLocation ?? const LatLng(0, 0),
                //     radius: sizer.w(250),
                //     strokeWidth: 1,
                //     strokeColor: AppColors.redAlert,
                //     fillColor: AppColors.redAlert.withAlpha(50),
                //   ),
                // },
              ),
            );
          }),

          _buildFloatingControls(sizer, mapController, context),
        ],
      ),
    );
  }

  Widget _buildFloatingControls(
    AppSizer sizer,
    MapController mapController,
    BuildContext context,
  ) {
    return SafeArea(
      child: Column(
        children: [
          _buildLocationInfo(sizer, mapController, context),
          Spacer(),
          _buildBottomControls(sizer, mapController, context),
        ],
      ),
    );
  }

  Widget _buildLocationInfo(
    AppSizer sizer,
    MapController mapController,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.all(sizer.w(16)),
      child: Container(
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
                  color: AppColors.black1.withAlpha((.8 * 255).round()),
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
                      textEditingController: mapController.pickupController,
                      googleAPIKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                      inputDecoration: InputDecoration(
                        hintText: AppStrings.yourLocation(context),
                        alignLabelWithHint: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        prefix: SizedBox(width: sizer.w(10)),
                      ),
                      debounceTime: 400,
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (dynamic prediction) {
                        final lat = double.parse(prediction.lat!);
                        final lng = double.parse(prediction.lng!);
                        mapController.setPickupLocation(LatLng(lat, lng));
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
                      googleAPIKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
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
                      getPlaceDetailWithLatLng: (dynamic prediction) {
                        // <-- dynamic here
                        final lat = double.parse(prediction.lat!);
                        final lng = double.parse(prediction.lng!);
                        mapController.setDestinationLocation(LatLng(lat, lng));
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
      ),
    );
  }

  Widget _buildBottomControls(
    AppSizer sizer,
    MapController mapController,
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
