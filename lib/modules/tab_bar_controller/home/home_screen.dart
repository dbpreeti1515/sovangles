import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_gifImage.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/home/controllers/map_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controllers
    final MapController mapController = Get.put(MapController());
    AppSizer as = AppSizer(context);

    // Initialize FlutterMap controller
    if (mapController.mapController == null) {
      mapController.setMapController(flutter_map.MapController());
    }

    return Scaffold(
      backgroundColor: AppColors.white1,
      body:
          //  Obx(
          //   () =>
          Stack(
            children: [
              // Full screen map
              //  _buildFullScreenMap(as, mapController),
              Center(child: Text('Map')),
              // Floating controls
              _buildFloatingControls(as, mapController),
            ],
          ),
      // ),
    );
  }

  Widget _buildFullScreenMap(AppSizer as, MapController mapController) {
    return flutter_map.FlutterMap(
      mapController: mapController.mapController,
      options: flutter_map.MapOptions(
        initialCenter: mapController.initialPosition,
        initialZoom: mapController.zoom,
        minZoom: 3.0,
        maxZoom: 18.0,
        onMapReady: () {
          // Map is ready
        },
      ),
      children: [
        flutter_map.TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.sovangels.app',
        ),
        Obx(() => flutter_map.MarkerLayer(markers: mapController.markers)),
      ],
    );
  }

  Widget _buildFloatingControls(AppSizer as, MapController mapController) {
    return SafeArea(
      child: Column(
        children: [
          // Top location info
          _buildLocationInfo(as, mapController),
          const Spacer(),
          // Bottom controls
          _buildBottomControls(as, mapController),
        ],
      ),
    );
  }

  Widget _buildLocationInfo(AppSizer as, MapController mapController) {
    return Padding(
      padding: EdgeInsets.all(as.w(16)),
      child: Obx(
        () => Column(
          spacing: as.h(16),
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(as.w(16)),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(as.w(12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: AppColors.primary, size: as.w(20)),
                  SizedBox(width: as.w(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          text: 'Where to?',
                          fontSize: as.w(14),
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  // if (mapController.isLoading)
                  Icon(Icons.mic, color: AppColors.primary, size: as.w(20)),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [_buildEmergencyButton(as)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls(AppSizer as, MapController mapController) {
    return Padding(
      padding: EdgeInsets.all(as.w(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side - Emergency button

          // Right side - Map controls
          Row(
            children: [
              _buildMapControlButton(
                as,
                Icons.my_location,
                'My Location',
                () => mapController.animateToUserLocation(),
              ),
              SizedBox(width: as.w(12)),
              _buildMapControlButton(
                as,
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

  Widget _buildEmergencyButton(AppSizer as) {
    return GestureDetector(
      onTap: () {
        // Navigate to SOS screen
        //Get.toNamed('/sos');
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: as.w(5), vertical: as.h(4)),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(as.w(5)),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withValues(alpha: 0.7),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppGifImage.nearbyAlerts,
              width: as.w(34),
              height: as.h(34),
              fit: BoxFit.contain,
              gaplessPlayback: true,
              repeat: ImageRepeat.repeat,
              isAntiAlias: true,
            ),
            SizedBox(width: as.w(8)),
            AppText(
              text: AppStrings.nearbyAlerts,
              fontSize: as.w(14),
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControlButton(
    AppSizer as,
    IconData icon,
    String tooltip,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: as.w(40),
        height: as.h(40),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(as.w(8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: as.w(20)),
      ),
    );
  }
}
