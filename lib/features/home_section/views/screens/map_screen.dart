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
import 'package:sovangels/data/services/chat_service.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart'
    show MapController;
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/features/home_section/widgets/route_detail_sheet.dart';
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
  final String? userId;
  final String? sosId;
  const MapScreen({super.key, this.initialLocation, this.userId, this.sosId});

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
    mapController.requestLocationPermission(context: context);

    if (widget.initialLocation != null) {
      mapController.setDestinationFromDeepLink(widget.initialLocation!);
    }

    if (widget.userId != null && widget.sosId != null) {
      mapController.sosId.value = widget.sosId ?? '';
      mapController.trackingUserId.value = widget.userId ?? '';
      ChatService().sosJoin(widget.userId ?? '', widget.sosId ?? '');
    }

    mapController.pickupFocusNode.addListener(_handlePickupFocusChange);
    mapController.destinationFocusNode.addListener(
      _handleDestinationFocusChange,
    );

    // ✅ ADD THESE TWO
    mapController.pickupController.addListener(_onPickupTextChanged);
    mapController.destinationController.addListener(_onDestinationTextChanged);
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
          mapController.getAllRoutes(context);
        }
      });
    }
  }

  void _onPickupTextChanged() {
    // Manual clear detected
    if (mapController.pickupController.text.trim().isEmpty &&
        mapController.pickupLocation.value != null) {
      mapController.clearPickupSelection();
    }
  }

  void _onDestinationTextChanged() {
    // Manual clear detected
    if (mapController.destinationController.text.trim().isEmpty &&
        mapController.destinationLocation.value != null) {
      mapController.clearDestinationSelection();
    }
  }

  @override
  void dispose() {
    mapController.pickupFocusNode.removeListener(_handlePickupFocusChange);
    mapController.destinationFocusNode.removeListener(
      _handleDestinationFocusChange,
    );

    // ✅ ADD THESE
    mapController.pickupController.removeListener(_onPickupTextChanged);
    mapController.destinationController.removeListener(
      _onDestinationTextChanged,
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
        floatingActionButton: SafeArea(
          child: InkWell(
            onTap: () {
              if (widget.userId != null && widget.sosId != null) {
                ChatService().sosLeave(widget.sosId ?? '');
              }
              mapController.isEditingFromHome.value = false;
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
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha((0.08 * 255).round()),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SvgPicture.asset(
                AppSvgs.arrowLeft,
                width: sizer.w(20),
                height: sizer.h(20),
                colorFilter: ColorFilter.mode(AppColors.black, BlendMode.srcIn),
              ),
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
                  compassEnabled: true,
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

            Obx(() {
              return mapController.isRouteLoading.value
                  ? const SizedBox.shrink()
                  : SafeArea(
                      child: Column(
                        children: [
                          SizedBox(height: sizer.h(42)),
                          _buildLocationInfo(sizer, mapController, context),
                        ],
                      ),
                    );
            }),

            Obx(() {
              final hasLocations =
                  mapController.pickupLocation.value != null &&
                  mapController.destinationLocation.value != null &&
                  mapController.pickupController.text.trim().isNotEmpty &&
                  mapController.destinationController.text.trim().isNotEmpty;

              return hasLocations
                  ? buildRouteDetailsBottomSheet(context, mapController)
                  : const SizedBox.shrink();
            }),

            // Compass Arrow
            Obx(() {
              final isRotated = mapController.bearing.value.abs() > 0.1;
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                right: sizer.w(16),
                bottom: sizer.h(220), // Above the bottom sheet/controls
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: isRotated ? 1.0 : 0.0,
                  child: IgnorePointer(
                    ignoring: !isRotated,
                    child: InkWell(
                      onTap: mapController.resetMapRotation,
                      child: Container(
                        padding: EdgeInsets.all(sizer.w(10)),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withAlpha(20),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Transform.rotate(
                          angle:
                              -mapController.bearing.value *
                              (3.141592653589793 / 180),
                          child: Icon(
                            Icons.navigation,
                            color: AppColors.red,
                            size: sizer.w(28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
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
                                  countries: mapController.currentCountries,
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
                                                  maxLines: 3,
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
                                      mapController.getAllRoutes(context);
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
                                  onPressed: () async {
                                    await mapController
                                        .requestLocationPermission(
                                          context: context,
                                          forceUpdate: true,
                                        );
                                    mapController.animateToUserLocation();

                                    if (mapController
                                            .destinationLocation
                                            .value !=
                                        null) {
                                      mapController.getAllRoutes(context);
                                    }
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
                                  countries: mapController.currentCountries,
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
                                    hintText: AppStrings.destination(context),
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
                                                  maxLines: 4,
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
                                    mapController.getAllRoutes(context);
                                  },
                                  itemClick: (dynamic prediction) async {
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
        log(
          "*************************${reportsController.selectedIncidentTypes}",
        );
        reportsController.createMapIncidentReport(
          context: context,
          category: 'general',
          lat: selectedHit.point.latitude.toString(),
          lng: selectedHit.point.longitude.toString(),
          selectedHit: selectedHit,
        );

        log(
          "*************************${reportsController.selectedIncidentTypes}",
        );
      },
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

        if (place.street?.isNotEmpty == true) {
          addressParts.add(place.street!);
        }
        if (place.subLocality?.isNotEmpty == true) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality?.isNotEmpty == true) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea?.isNotEmpty == true) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country?.isNotEmpty == true) {
          addressParts.add(place.country!);
        }

        return addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Unknown Location';
      }

      return 'Unknown Location';
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
      Fluttertoast.showToast(
        msg: 'Failed to get address for selected location',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return 'Unknown Location';
    }
  }
}
