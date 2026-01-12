import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' hide Marker;
import 'package:sovangels/data/notificationSection/notification_service.dart';
import 'package:sovangels/features/home_section/controllers/current_user_controller.dart';
import 'package:sovangels/features/home_section/widgets/alert_bottomsheet.dart';
import 'package:sovangels/features/home_section/widgets/shimmer_card.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/home_section/controllers/home_controller.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeScreenController mapController = Get.put(HomeScreenController());
  final NotificationService notificationService = NotificationService();
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await notificationService.requestPermission();
      await mapController.requestLocationPermission(context);
    });
    mapController.loadCustomMarkerIcon(context);

    // Restore emergency snackbar if it was active
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        try {
          // Try to find existing controller, or create new one
          SosController sosController;
          if (Get.isRegistered<SosController>()) {
            sosController = Get.find<SosController>();
          } else {
            sosController = Get.put(SosController());
          }
          // Update context and restore snackbar
          // sosController.context = context;
          await sosController.restoreEmergencySnackBar(context);
        } catch (e) {
          log('Error restoring emergency snackbar: $e');
        }
      }
    });
  }

  final CurrentUserController currentUserController = Get.put(
    CurrentUserController(),
  );

  @override
  Widget build(BuildContext context) {
    final SosController sosController = Get.put(SosController());
    final LanguageController languageController =
        Get.find<LanguageController>();

    AppSizer sizer = AppSizer(context);

    String apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
    log("API Key: $apiKey");

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          Obx(() {
            if (mapController.isLoading.value) {
              return Positioned.fill(
                child: Stack(children: [buildWaveShimmer()]),
              );
            }

            final currentLocale =
                languageController.appLocale.value.languageCode;
            return GoogleMap(
              onMapCreated: (controller) {
                mapController.setMapController(controller);
                log("Google Map reloaded with locale: $currentLocale");
              },

              initialCameraPosition: CameraPosition(
                target:
                    mapController.userLocation.value ??
                    mapController.defaultLocation.value ??
                    LatLng(22.7196, 75.8577),
                zoom: mapController.zoom.value,
              ),
              webCameraControlPosition: WebCameraControlPosition.bottomLeft,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              zoomControlsEnabled: true,
              onCameraMove: mapController.onCameraMove,
              markers: mapController.markers.toSet(),
              heatmaps: _buildHeatmaps(mapController),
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
    return Padding(
      padding: EdgeInsets.all(sizer.w(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Obx(() {
            final bool isDisabled = sosController.isSnackBarActive.value;
            return GestureDetector(
              onTap: isDisabled
                  ? () {
                      Fluttertoast.showToast(
                        msg: AppStrings.alertIsActiveRouteSearchIsDisabled(
                          context,
                        ),
                      );
                    }
                  : () {
                      context.push(AppConstants.mapRoute);
                    },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(sizer.w(16)),
                decoration: BoxDecoration(
                  color: AppColors.white.withAlpha((0.95 * 255).round()),
                  borderRadius: BorderRadius.circular(sizer.w(12)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha((0.1 * 255).round()),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      AppSvgs.searchIcon,
                      width: sizer.w(20),
                      height: sizer.h(20),
                    ),
                    SizedBox(width: sizer.w(6)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            text: AppStrings.whereTo(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.greyText7,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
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
                () => mapController.animateToUserLocation(context),
              ),
              SizedBox(width: sizer.w(12)),
              _buildMapControlButton(
                sizer,
                Icons.refresh,
                () => mapController.refreshLocation(context),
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
        AlertBottomSheet.showAlertBottomSheet(context);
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
              color: Colors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: sizer.w(20)),
      ),
    );
  }

  // ------------------- Build Heatmaps with null safety -----------------
  Set<Heatmap> _buildHeatmaps(HomeScreenController mapController) {
    try {
      // Group heatmap points by gridColor
      final Map<String, List<WeightedLatLng>> colorGroups = {};

      // Add nearby report locations grouped by color
      if (mapController.heatmapPoints.isNotEmpty) {
        log(
          "Adding ${mapController.heatmapPoints.length} nearby report locations",
        );
        for (final heatmapPoint in mapController.heatmapPoints) {
          // Validate coordinates
          if (heatmapPoint.position.latitude >= -90 &&
              heatmapPoint.position.latitude <= 90 &&
              heatmapPoint.position.longitude >= -180 &&
              heatmapPoint.position.longitude <= 180) {
            // Use gridColor from API, fallback to DC2626 (Red) if empty
            final colorKey = heatmapPoint.gridColor.isNotEmpty
                ? heatmapPoint.gridColor.trim().toUpperCase()
                : 'DC2626'; // Default red (DC2626) if no color provided

            colorGroups.putIfAbsent(colorKey, () => []);
            colorGroups[colorKey]!.add(
              WeightedLatLng(heatmapPoint.position, weight: 3),
            );
          }
        }
      }

      // Only create heatmaps if we have data
      if (colorGroups.isEmpty) {
        return {};
      }

      // Create separate heatmap for each color group
      final Set<Heatmap> heatmaps = {};
      int heatmapIndex = 0;

      colorGroups.forEach((gridColor, heatmapData) {
        try {
          // Parse hex color string to Color
          final Color baseColor = _parseHexColor(gridColor);

          log(
            "Creating heatmap for color $gridColor with ${heatmapData.length} points",
          );

          final heatmap = Heatmap(
            heatmapId: HeatmapId('heatmap_$heatmapIndex'),
            data: heatmapData,
            radius: HeatmapRadius.fromPixels(
              mapController.getDynamicRadius(mapController.zoom.value),
            ),
            gradient: HeatmapGradient([
              HeatmapGradientColor(baseColor.withAlpha(100), 0.1),
              HeatmapGradientColor(baseColor.withAlpha(150), 0.3),
              HeatmapGradientColor(baseColor.withAlpha(200), 0.6),
              HeatmapGradientColor(baseColor.withAlpha(255), 1.0),
            ], colorMapSize: 256),
          );

          heatmaps.add(heatmap);
          heatmapIndex++;
        } catch (e) {
          log("Error creating heatmap for color $gridColor: $e");
        }
      });

      return heatmaps;
    } catch (e) {
      log("Error building heatmaps: $e");
      return {};
    }
  }

  // Helper function to parse hex color string to Color
  // Supports: DC2626 (Red), FF8C00 (Orange), FFD700 (Yellow)
  Color _parseHexColor(String hexColor) {
    try {
      // Remove # if present and convert to uppercase for consistency
      String hex = hexColor.replaceAll('#', '').trim().toUpperCase();

      // Handle 3-digit hex colors (e.g., #F00 -> #FF0000)
      if (hex.length == 3) {
        hex = hex.split('').map((char) => '$char$char').join();
      }

      // Validate hex length (should be 6 characters for RGB)
      if (hex.length != 6) {
        throw FormatException(
          'Invalid hex color length: $hex (expected 6 characters)',
        );
      }

      // Parse hex to int
      final int colorValue = int.parse(hex, radix: 16);

      // Add alpha channel (0xFF = fully opaque) and combine with RGB
      return Color(0xFF000000 | colorValue);
    } catch (e) {
      log("Error parsing hex color $hexColor: $e");
      // Fallback to DC2626 (Red from API)
      return const Color(0xFFDC2626);
    }
  }
}
