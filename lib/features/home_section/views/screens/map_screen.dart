import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart'
    show MapController, TravelMode;
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/features/home_section/widgets/shimmer_card.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/internet_check/internet_check_wrapper.dart';

class MapScreen extends StatefulWidget {
  final LatLng? initialLocation;
  const MapScreen({super.key, this.initialLocation});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final ReportsController reportsController = Get.put(ReportsController());
  final MapController mapController = Get.put(MapController());

  @override
  void initState() {
    super.initState();
    mapController.loadCustomMarkerIcon();
    mapController.requestLocationPermission();
    // Handle deep linked location - set as destination and search for routes
    if (widget.initialLocation != null) {
      mapController.setDestinationFromDeepLink(widget.initialLocation!);
    } else {
      mapController.requestLocationPermission();
    }

    // Add listener to pickup focus node to move focus to destination when search is pressed
    mapController.pickupFocusNode.addListener(_handlePickupFocusChange);

    // Add listener to destination focus node to trigger search when done/search is pressed
    mapController.destinationFocusNode.addListener(
      _handleDestinationFocusChange,
    );
  }

  void _handlePickupFocusChange() {
    // When pickup field loses focus (user pressed search), move focus to destination
    if (!mapController.pickupFocusNode.hasFocus &&
        mapController.pickupController.text.isNotEmpty &&
        mapController.destinationController.text.isEmpty) {
      // Move focus to destination field after a short delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && mapController.destinationController.text.isEmpty) {
          mapController.destinationFocusNode.requestFocus();
        }
      });
    }
  }

  void _handleDestinationFocusChange() {
    // When destination field loses focus (user pressed search/done), trigger route search
    if (!mapController.destinationFocusNode.hasFocus &&
        mapController.destinationController.text.isNotEmpty &&
        mapController.pickupLocation.value != null &&
        mapController.destinationLocation.value != null &&
        !mapController.isRouteLoading.value) {
      // Small delay to ensure location is set from autocomplete
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && mapController.destinationLocation.value != null) {
          mapController.getAllRoutes();
        }
      });
    }
  }

  @override
  void dispose() {
    // Clean up listeners
    mapController.pickupFocusNode.removeListener(_handlePickupFocusChange);
    mapController.destinationFocusNode.removeListener(
      _handleDestinationFocusChange,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppSizer sizer = AppSizer(context);

    return InternetCheckWrapper(
      child: Scaffold(
        backgroundColor: AppColors.white1,
        floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
        floatingActionButton: InkWell(
          onTap: () {
            context.pop();
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: sizer.h(10),
              horizontal: sizer.w(12),
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(sizer.w(10)),
            ),
            child: SvgPicture.asset(
              AppSvgs.arrowLeft,
              width: sizer.w(20),
              height: sizer.h(20),
              colorFilter: ColorFilter.mode(AppColors.black, BlendMode.srcIn),
            ),
          ),
        ),
        body: Stack(
          children: [
            Obx(() {
              if (mapController.isLoading.value) {
                return Positioned.fill(
                  child: Stack(children: [buildWaveShimmer()]),
                );
              }

              return SafeArea(
                top: false,
                bottom: false,
                child: GoogleMap(
                  onMapCreated: (controller) {
                    mapController.setMapController(controller);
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
                  polylines: mapController.polylines.toSet(),
                  markers: mapController.locationMarkers.toSet(),
                  // circles: mapController.incidentCircles.toSet(),
                  // mapType: MapType.satellite,
                ),
              );
            }),
            Obx(() {
              if (!mapController.isRouteLoading.value) {
                return const SizedBox.shrink();
              }
              return Stack(children: [buildWaveShimmer()]);
            }),
            _buildFloatingControls(sizer, mapController, context),
            // _buildNavigationOverlay(sizer, mapController),
            // Route Details Draggable Sheet - shows when routes are available
            // Hide when navigating to avoid overlap with navigation overlay
            Obx(
              () =>
                  (mapController.selectedRouteId.value.isNotEmpty ||
                          mapController.polylines.isNotEmpty) &&
                      mapController.pickupLocation.value != null &&
                      mapController.destinationLocation.value != null
                  ? _buildRouteDetailsBottomSheet(context, mapController)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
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
          SizedBox(height: sizer.h(42)),
          _buildLocationInfo(sizer, mapController, context),
          Spacer(),
          //  _buildBottomControls(sizer, mapController, context),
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
      padding: EdgeInsets.symmetric(horizontal: sizer.w(18)),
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
                                  textInputAction: TextInputAction.search,
                                  getPlaceDetailWithLatLng: (dynamic prediction) {
                                    final lat = double.parse(prediction.lat!);
                                    final lng = double.parse(prediction.lng!);
                                    mapController.setPickupLocation(
                                      LatLng(lat, lng),
                                    );
                                    // Move focus to destination after selecting pickup
                                    if (mapController
                                        .destinationController
                                        .text
                                        .isEmpty) {
                                      Future.delayed(
                                        const Duration(milliseconds: 300),
                                        () {
                                          mapController.destinationFocusNode
                                              .requestFocus();
                                        },
                                      );
                                    } else {
                                      // If destination is already set, trigger route search
                                      FocusScope.of(context).unfocus();
                                      mapController.getAllRoutes();
                                    }
                                  },
                                  itemClick: (dynamic prediction) {
                                    mapController.pickupController.text =
                                        prediction.description!;
                                    mapController.pickupFocusNode.unfocus();
                                    // Move focus to destination or trigger search
                                    if (mapController
                                        .destinationController
                                        .text
                                        .isEmpty) {
                                      mapController.destinationFocusNode
                                          .requestFocus();
                                    } else {
                                      mapController.destinationFocusNode
                                          .unfocus();
                                      FocusScope.of(context).unfocus();
                                      mapController.getAllRoutes();
                                    }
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
                                  tooltip: AppStrings.myLocation(context),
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
                                  textInputAction: TextInputAction.search,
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
                                  getPlaceDetailWithLatLng: (dynamic prediction) {
                                    final lat = double.parse(prediction.lat!);
                                    final lng = double.parse(prediction.lng!);
                                    mapController.setDestinationLocation(
                                      LatLng(lat, lng),
                                    );
                                    // Trigger route search when destination is selected
                                    FocusScope.of(context).unfocus();
                                    mapController.getAllRoutes();
                                  },
                                  itemClick: (dynamic prediction) {
                                    mapController.destinationController.text =
                                        prediction.description!;
                                    mapController.pickupFocusNode.unfocus();
                                    mapController.destinationFocusNode
                                        .unfocus();
                                    FocusScope.of(context).unfocus();
                                    // Trigger route search
                                    mapController.getAllRoutes();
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
                      // SizedBox(height: sizer.h(10)),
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
      );
      return;
    }

    final alreadySelected = controller.isRouteSelected(selectedHit.polylineId);

    if (!alreadySelected) {
      controller.selectRoute(selectedHit.polylineId, context: context);

      AppSnackBar.showSnackbar(
        context: context,
        message: controller.isNavigating.value
            ? AppStrings.routeChangedNavigationUpdated(context)
            : AppStrings.routeSelectedTapAgainToReportIncident(context),
      );
      return;
    }

    InsidentBottomSheet.incidentSheet(
      context,
      routeReportData: controller.routeReportData,
      position: LatLng(
        selectedHit.point.latitude.toDouble(),
        selectedHit.point.longitude.toDouble(),
      ),
      onReportSubmitted: () {
        print(
          "*************************${reportsController.selectedIncidentTypes}",
        );
        reportsController.createMapIncidentReport(
          context: context,
          category: 'general',
          lat: selectedHit.point.latitude.toString(),
          lng: selectedHit.point.longitude.toString(),
          selectedHit: selectedHit,
        );

        print(
          "*************************${reportsController.selectedIncidentTypes}",
        );
      },
    );
  }

  Widget _buildRouteDetailsBottomSheet(
    BuildContext context,
    MapController mapController,
  ) {
    final AppSizer sizer = AppSizer(context);
    final screenHeight = MediaQuery.of(context).size.height;
    return Positioned.fill(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: screenHeight,
          child: DraggableScrollableSheet(
            initialChildSize: 0.35, // Start at 35% of screen height
            minChildSize: 0.10, // Minimum 25% of screen height
            maxChildSize: 0.4, // Maximum 75% of screen height
            expand: false,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sizer.w(20)),
                    topRight: Radius.circular(sizer.w(20)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha((0.15 * 255).round()),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: sizer.w(40),
                          height: sizer.h(4),
                          margin: EdgeInsets.only(
                            top: sizer.h(8),
                            bottom: sizer.h(12),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.grey2,
                            borderRadius: BorderRadius.circular(sizer.w(2)),
                          ),
                        ),
                      ),
                      // Content starts here
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: sizer.w(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Route info display
                                Obx(() {
                                  if (mapController
                                          .routeDistance
                                          .value
                                          .isEmpty &&
                                      mapController
                                          .routeDuration
                                          .value
                                          .isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (mapController
                                              .availableRouteIds
                                              .length >
                                          1) ...[
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: mapController
                                                .availableRouteIds
                                                .map((id) {
                                                  final details = mapController
                                                      .routeDetails[id];
                                                  final isSelected =
                                                      mapController
                                                          .selectedRouteId
                                                          .value ==
                                                      id;
                                                  final label =
                                                      details?['label'] ?? '';
                                                  final duration =
                                                      details?['duration'] ??
                                                      '';

                                                  return Padding(
                                                    padding: EdgeInsets.only(
                                                      right: sizer.w(8),
                                                    ),
                                                    child: ChoiceChip(
                                                      labelPadding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: sizer.w(
                                                              6,
                                                            ),
                                                            vertical: sizer.h(
                                                              2,
                                                            ),
                                                          ),
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: sizer.w(
                                                              4,
                                                            ),
                                                            vertical: sizer.h(
                                                              2,
                                                            ),
                                                          ),
                                                      label: IntrinsicWidth(
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            AppText(
                                                              text: label,
                                                              fontSize: sizer.w(
                                                                9,
                                                              ),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: isSelected
                                                                  ? AppColors
                                                                        .white
                                                                  : AppColors
                                                                        .primary,
                                                              maxLines: 1,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                            SizedBox(
                                                              height: sizer.h(
                                                                1,
                                                              ),
                                                            ),
                                                            AppText(
                                                              text: duration,
                                                              fontSize: sizer.w(
                                                                10,
                                                              ),
                                                              color: isSelected
                                                                  ? AppColors
                                                                        .white
                                                                  : AppColors
                                                                        .black,
                                                              maxLines: 1,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      selected: isSelected,
                                                      onSelected: (_) =>
                                                          mapController
                                                              .selectRoute(id),
                                                      selectedColor:
                                                          AppColors.primary,
                                                      backgroundColor:
                                                          AppColors.grey2,
                                                      checkmarkColor:
                                                          AppColors.white,
                                                    ),
                                                  );
                                                })
                                                .toList(),
                                          ),
                                        ),
                                        SizedBox(height: sizer.h(10)),
                                      ],
                                    ],
                                  );
                                }),
                                // Travel Mode Selection
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Obx(
                                      () => _buildCompactTravelModeButton(
                                        sizer: sizer,
                                        icon: Icons.directions_car,
                                        label: 'Drive',
                                        isSelected:
                                            mapController
                                                .selectedTravelMode
                                                .value ==
                                            TravelMode.bicycling,
                                        onTap: () => mapController
                                            .setTravelMode(TravelMode.bicycling),
                                      ),
                                    ),
                                    Obx(
                                      () => _buildCompactTravelModeButton(
                                        sizer: sizer,
                                        icon: Icons.directions_bike,
                                        label: AppStrings.cycling(context),
                                        isSelected:
                                            mapController
                                                .selectedTravelMode
                                                .value ==
                                            TravelMode.twoWheeler,
                                        onTap: () =>
                                            mapController.setTravelMode(
                                              TravelMode.twoWheeler,
                                            ),
                                      ),
                                    ),
                                    Obx(
                                      () => _buildCompactTravelModeButton(
                                        sizer: sizer,
                                        icon: Icons.directions_walk,
                                        label: AppStrings.walking(context),
                                        isSelected:
                                            mapController
                                                .selectedTravelMode
                                                .value ==
                                            TravelMode.walking,
                                        onTap: () => mapController
                                            .setTravelMode(TravelMode.walking),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: sizer.h(16)),
                                // Route Info - Show real-time if available, otherwise show route estimate
                                Obx(() {
                                  final showRealTime =
                                      mapController
                                          .realTimeDistance
                                          .value
                                          .isNotEmpty &&
                                      mapController
                                          .realTimeDuration
                                          .value
                                          .isNotEmpty;
                                  final showRouteInfo =
                                      mapController
                                          .routeDistance
                                          .value
                                          .isNotEmpty &&
                                      mapController
                                          .routeDuration
                                          .value
                                          .isNotEmpty;

                                  if (!showRealTime && !showRouteInfo) {
                                    return const SizedBox.shrink();
                                  }

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Real-time distance and time from current location
                                      if (showRealTime)
                                        Container(
                                          padding: EdgeInsets.all(sizer.w(12)),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              sizer.w(10),
                                            ),
                                            border: Border.all(
                                              color: AppColors.primary,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.my_location,
                                                size: sizer.w(18),
                                                color: AppColors.primary,
                                              ),
                                              SizedBox(width: sizer.w(10)),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    AppText(
                                                      text:
                                                          AppStrings.fromYourLocation(
                                                            context,
                                                          ),
                                                      fontSize: sizer.w(11),
                                                      color: AppColors.greyText,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    SizedBox(
                                                      height: sizer.h(4),
                                                    ),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.access_time,
                                                          size: sizer.w(16),
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                        SizedBox(
                                                          width: sizer.w(6),
                                                        ),
                                                        AppText(
                                                          text: mapController
                                                              .realTimeDuration
                                                              .value,
                                                          fontSize: sizer.w(14),
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              AppColors.black,
                                                        ),
                                                        SizedBox(
                                                          width: sizer.w(12),
                                                        ),
                                                        Icon(
                                                          Icons.straighten,
                                                          size: sizer.w(16),
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                        SizedBox(
                                                          width: sizer.w(6),
                                                        ),
                                                        AppText(
                                                          text: mapController
                                                              .realTimeDistance
                                                              .value,
                                                          fontSize: sizer.w(14),
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              AppColors.black,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (showRealTime && showRouteInfo)
                                        SizedBox(height: sizer.h(12)),
                                      // Route estimate
                                      if (showRouteInfo)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.route,
                                              size: sizer.w(20),
                                              color: AppColors.greyText,
                                            ),
                                            SizedBox(width: sizer.w(12)),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  AppText(
                                                    text:
                                                        AppStrings.routeEstimate(
                                                          context,
                                                        ),
                                                    fontSize: sizer.w(11),
                                                    color: AppColors.greyText,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  SizedBox(height: sizer.h(4)),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.access_time,
                                                        size: sizer.w(16),
                                                        color:
                                                            AppColors.greyText,
                                                      ),
                                                      SizedBox(
                                                        width: sizer.w(6),
                                                      ),
                                                      AppText(
                                                        text: mapController
                                                            .routeDuration
                                                            .value,
                                                        fontSize: sizer.w(14),
                                                        fontWeight:
                                                            FontWeight.normal,
                                                        color:
                                                            AppColors.greyText,
                                                      ),
                                                      SizedBox(
                                                        width: sizer.w(12),
                                                      ),
                                                      Icon(
                                                        Icons.straighten,
                                                        size: sizer.w(16),
                                                        color:
                                                            AppColors.greyText,
                                                      ),
                                                      SizedBox(
                                                        width: sizer.w(6),
                                                      ),
                                                      AppText(
                                                        text: mapController
                                                            .routeDistance
                                                            .value,
                                                        fontSize: sizer.w(14),
                                                        color:
                                                            AppColors.greyText,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  );
                                }),
                                SizedBox(height: sizer.h(16)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCompactTravelModeButton({
    required AppSizer sizer,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: sizer.w(4)),
          padding: EdgeInsets.symmetric(
            vertical: sizer.h(12),
            horizontal: sizer.w(8),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.lightWhite,
            borderRadius: BorderRadius.circular(sizer.w(10)),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.grey2,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: sizer.w(22),
                color: isSelected ? AppColors.primary : AppColors.greyText,
              ),
              SizedBox(height: sizer.h(4)),
              AppText(
                text: label,
                fontSize: sizer.w(11),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primary : AppColors.greyText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reverse geocode to get address from coordinates
  Future<String> getAddressFromLatLng(LatLng location) async {
    try {
      final placemarks = await placemarkFromCoordinates(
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

        return addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Unknown Location';
      } else {
        return 'Unknown Location';
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
      Fluttertoast.showToast(
        msg: 'Failed to get address for selected location',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      return 'Unknown Location';
    }
  }
}
