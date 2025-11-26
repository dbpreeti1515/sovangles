import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/features/home_section/widgets/shimmer_card.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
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

    final AppSizer sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white1,
      floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
      floatingActionButton: InkWell(
        onTap: () {
          context.pop();
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: sizer.h(10),
            horizontal: sizer.w(10),
          ),
          decoration: BoxDecoration(
            color: AppColors.blueBorder.withAlpha((.5 * 255).round()),
            borderRadius: BorderRadius.circular(sizer.w(50)),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withAlpha((.1 * 255).round()),
                blurRadius: sizer.w(6),
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SvgPicture.asset(
            AppSvgs.arrowLeft,
            width: sizer.w(20),
            height: sizer.h(20),
          ),
        ),
      ),
      body: Stack(
        children: [
          Obx(() {
            if (mapController.isLoading.value) {
              return Positioned.fill(
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: buildWaveShimmer(),
                ),
              );
            }

            final currentLocale =
                languageController.appLocale.value.languageCode;

            return GoogleMap(
              onMapCreated: (controller) {
                mapController.setMapController(controller);
                log("Google Map reloaded with locale: $currentLocale");
              },

              onCameraMove: mapController.onCameraMove,
              onTap: (position) =>
                  _handleMapTap(context, mapController, position),
              initialCameraPosition: CameraPosition(
                target: mapController.userLocation.value ?? LatLng(0, 0),
                zoom: mapController.zoom.value,
              ),
              webCameraControlPosition: WebCameraControlPosition.bottomLeft,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              polylines: Set<Polyline>.from(mapController.polylines),
              markers: mapController.locationMarkers,
            );
          }),
          Obx(() {
            if (!mapController.isRouteLoading.value) {
              return const SizedBox.shrink();
            }
            return Container(
              color: Colors.black26,
              alignment: Alignment.center,
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: buildWaveShimmer(),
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
          SizedBox(height: sizer.h(25)),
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
    final LanguageController languageController =
        Get.find<LanguageController>();
    log(
      "----------------------------------------------------------${dotenv.env['GOOGLE_MAPS_API_KEY']}",
    );
    log(
      "------------------------------------------------------${languageController.appLocale.value.languageCode}",
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          vertical: sizer.h(10),
          horizontal: sizer.w(20),
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(sizer.w(10)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha((.1 * 255).round()),
              blurRadius: sizer.w(6),
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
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
                      height: sizer.h(45),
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
                        height: sizer.h(40),
                        child: Obx(
                          () => Row(
                            children: [
                              Expanded(
                                child: GooglePlaceAutoCompleteTextField(
                                  language: languageController
                                      .appLocale
                                      .value
                                      .languageCode,

                                  boxDecoration: BoxDecoration(),
                                  focusNode: mapController.pickupFocusNode,
                                  textEditingController:
                                      mapController.pickupController,
                                  googleAPIKey:
                                      dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                                  textStyle: GoogleFonts.montserrat(
                                    color: AppColors.blueText3,
                                    fontSize: sizer.w(15),
                                  ),
                                  inputDecoration: InputDecoration(
                                    hintText: AppStrings.yourLocation(context),
                                    alignLabelWithHint: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    prefix: SizedBox(width: sizer.w(10)),
                                    hintStyle: GoogleFonts.montserrat(
                                      color: AppColors.blueText3,
                                      fontSize: sizer.w(15),
                                    ),
                                  ),

                                  // ⭐ Custom suggestion tile UI
                                  itemBuilder:
                                      (context, index, Prediction prediction) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: sizer.h(12),
                                            horizontal: sizer.w(16),
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            border: Border(
                                              bottom: BorderSide(
                                                color: AppColors.grey2,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.location_on,
                                                color: AppColors.red,
                                                size: sizer.w(20),
                                              ),
                                              SizedBox(width: sizer.w(10)),
                                              Expanded(
                                                child: AppText(
                                                  text:
                                                      prediction.description ??
                                                      "",
                                                  color: AppColors.blackText,
                                                  fontSize: sizer.w(13),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                  debounceTime: 400,
                                  isLatLngRequired: true,
                                  isCrossBtnShown: false,
                                  textInputAction: TextInputAction.next,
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
                                    mapController.pickupFocusNode.unfocus();
                                    mapController.destinationFocusNode
                                        .unfocus();
                                    FocusScope.of(context).unfocus();
                                  },
                                ),
                              ),
                              SizedBox(
                                width: sizer.w(40),
                                child: IconButton(
                                  onPressed: mapController.clearPickupSelection,
                                  icon: const Icon(Icons.close),
                                ),
                              ),
                              SizedBox(
                                width: sizer.w(40),
                                child: IconButton(
                                  onPressed: () {
                                    // mapController.pickupController.clear();
                                    mapController.requestLocationPermission();
                                    mapController.animateToUserLocation();
                                  },
                                  icon: Icon(Icons.my_location),
                                ),
                              ),
                            ],
                          ),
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
                        height: sizer.h(40),
                        child: Obx(
                          () => Row(
                            children: [
                              Expanded(
                                child: GooglePlaceAutoCompleteTextField(
                                  boxDecoration: BoxDecoration(),
                                  language: languageController
                                      .appLocale
                                      .value
                                      .languageCode,
                                  focusNode: mapController.destinationFocusNode,
                                  textInputAction: TextInputAction.done,
                                  textEditingController:
                                      mapController.destinationController,
                                  textStyle: GoogleFonts.montserrat(
                                    fontSize: sizer.w(15),
                                  ),
                                  googleAPIKey:
                                      dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                                  inputDecoration: InputDecoration(
                                    hintText: "Destination",
                                    alignLabelWithHint: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    prefix: SizedBox(width: sizer.w(10)),
                                    hintStyle: GoogleFonts.montserrat(
                                      color: AppColors.greyText,
                                      fontSize: sizer.w(15),
                                    ),
                                  ),
                                  itemBuilder:
                                      (context, index, Prediction prediction) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: sizer.h(12),
                                            horizontal: sizer.w(16),
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            border: Border(
                                              bottom: BorderSide(
                                                color: AppColors.grey2,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.location_on,
                                                color: AppColors.red,
                                                size: sizer.w(20),
                                              ),
                                              SizedBox(width: sizer.w(10)),
                                              Expanded(
                                                child: AppText(
                                                  text:
                                                      prediction.description ??
                                                      "",
                                                  color: AppColors.blackText,
                                                  fontSize: sizer.w(13),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                  debounceTime: 400,
                                  isCrossBtnShown: false,
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (dynamic prediction) {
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
                                    mapController.destinationController.text =
                                        prediction.description!;
                                    mapController.pickupFocusNode.unfocus();
                                    mapController.destinationFocusNode
                                        .unfocus();
                                    FocusScope.of(context).unfocus();
                                  },
                                ),
                              ),
                              SizedBox(
                                width: sizer.w(40),
                                child: IconButton(
                                  onPressed:
                                      mapController.clearDestinationSelection,
                                  icon: const Icon(Icons.close),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: sizer.h(10)),
                    ],
                  ),
                ),
              ],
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
          _buildMapControlButton(
            tooltip: AppStrings.refreshLocation(context),
            sizer: sizer,
            icon: Icons.refresh,
            onTap: () => mapController.refreshLocation(),
          ),
        ],
      ),
    );
  }

  Widget _buildMapControlButton({
    required AppSizer sizer,
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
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
              color: Colors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: AppColors.primary, size: sizer.w(20)),
          tooltip: tooltip,
        ),
      ),
    );
  }

  Future<void> _handleMapTap(
    BuildContext context,
    MapController controller,
    LatLng position,
  ) async {
    final selectedHit = controller.findNearestRoutePoint(position);

    if (selectedHit == null) {
      AppSnackBar.showSnackbar(
        context: context,
        message: AppStrings.tapCloserToRouteToReportIncident(context),
        // message: "Tap closer to the route to report an incident.",
      );
      return;
    }

    final alreadySelected = controller.isRouteSelected(selectedHit.polylineId);

    // If changing route during navigation, update it
    if (!alreadySelected) {
      controller.selectRoute(selectedHit.polylineId, context: context);
      if (controller.isNavigating.value) {
        AppSnackBar.showSnackbar(
          context: context,
          message: AppStrings.routeChangedNavigationUpdated(context),
        );
      } else {
        AppSnackBar.showSnackbar(
          context: context,
          message: AppStrings.routeSelectedTapAgainToReportIncident(context),
        );
      }
      return;
    }
    InsidentBottomSheet.incidentSheet(
      context,
      onReportSubmitted: () {
        controller.markRouteIncident(selectedHit);
        controller.addMarker(selectedHit.point);
      },
    );
  }
}
