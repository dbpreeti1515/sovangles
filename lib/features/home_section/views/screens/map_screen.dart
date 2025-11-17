import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/features/home_section/widgets/shimmer_card.dart';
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

    final AppSizer sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Obx(() {
            if (mapController.isLoading) {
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
                debugPrint("Google Map reloaded with locale: $currentLocale");
              },

              onCameraMove: mapController.onCameraMove,
              onTap: (position) =>
                  _handleMapTap(context, mapController, position),
              initialCameraPosition: CameraPosition(
                target: mapController.initialPosition,
                zoom: mapController.zoom,
              ),
              webCameraControlPosition: WebCameraControlPosition.bottomLeft,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              polylines: Set<Polyline>.from(mapController.polylines),
              circles: mapController.incidentCircles,
              markers: mapController.locationMarkers,
            );
          }),
          Obx(() {
            if (!mapController.isRouteLoading) return const SizedBox.shrink();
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
        children: [_buildLocationInfo(sizer, mapController, context)],
      ),
    );
  }

  Widget _buildLocationInfo(
    AppSizer sizer,
    MapController mapController,
    BuildContext context,
  ) {
    print(
      "----------------------------------------------------------${dotenv.env['GOOGLE_MAPS_API_KEY']}",
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: EdgeInsets.all(sizer.w(25)),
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
                        child: GooglePlaceAutoCompleteTextField(
                          boxDecoration: BoxDecoration(),
                          focusNode: mapController.pickupFocusNode,
                          textEditingController: mapController.pickupController,
                          googleAPIKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                          inputDecoration: InputDecoration(
                            hintText: AppStrings.yourLocation(context),
                            alignLabelWithHint: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            prefix: SizedBox(width: sizer.w(10)),
                            hintStyle: TextStyle(color: AppColors.blueText3),
                          ),
                          debounceTime: 400,
                          isLatLngRequired: true,
                          isCrossBtnShown: true,
                          getPlaceDetailWithLatLng: (dynamic prediction) {
                            final lat = double.parse(prediction.lat!);
                            final lng = double.parse(prediction.lng!);
                            mapController.setPickupLocation(LatLng(lat, lng));
                          },
                          itemClick: (dynamic prediction) {
                            mapController.pickupController.text =
                                prediction.description!;
                            mapController.pickupFocusNode.unfocus();
                            mapController.destinationFocusNode.unfocus();
                            FocusScope.of(context).unfocus();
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
                        height: sizer.h(40),
                        child: GooglePlaceAutoCompleteTextField(
                          boxDecoration: BoxDecoration(),
                          focusNode: mapController.destinationFocusNode,
                          textInputAction: TextInputAction.done,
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
                            mapController.setDestinationLocation(
                              LatLng(lat, lng),
                            );
                          },
                          itemClick: (dynamic prediction) {
                            // <-- dynamic here
                            mapController.destinationController.text =
                                prediction.description!;
                            mapController.pickupFocusNode.unfocus();
                            mapController.destinationFocusNode.unfocus();
                            FocusScope.of(context).unfocus();
                          },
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

  Future<void> _handleMapTap(
    BuildContext context,
    MapController controller,
    LatLng position,
  ) async {
    final selectedHit = controller.findNearestRoutePoint(position);

    if (selectedHit == null) {
      Fluttertoast.showToast(
        msg: "Tap closer to the route to report an incident.",
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return incidentSheet(
          sheetContext,
          onReportSubmitted: () {
            controller.markRouteIncident(selectedHit);
          },
        );
      },
    );
  }
}
