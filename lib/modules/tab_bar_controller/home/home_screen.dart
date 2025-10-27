import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/home/controllers/map_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controllers
    final MapController mapController = Get.put(MapController());
    AppSizer as = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Obx(
        () => Stack(
          children: [
            // Full screen map
            _buildFullScreenMap(as, mapController),
            // Floating controls
            _buildFloatingControls(as, mapController),
          ],
        ),
      ),
    );
  }

  Widget _buildFullScreenMap(AppSizer as, MapController mapController) {
    return Obx(
      () => GoogleMap(
        initialCameraPosition: mapController.initialPosition,
        markers: mapController.markers,
        onMapCreated: (GoogleMapController controller) {
          mapController.setMapController(controller);
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapType: MapType.normal,
        compassEnabled: true,
        mapToolbarEnabled: false,
      ),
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
        () => Container(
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
              Container(
                width: as.w(40),
                height: as.h(40),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(as.w(8)),
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: as.w(20),
                ),
              ),
              SizedBox(width: as.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: 'Current Location',
                      fontSize: as.w(14),
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: as.h(2)),
                    AppText(
                      text: mapController.currentLocation.isNotEmpty
                          ? mapController.currentLocation
                          : 'Getting location...',
                      fontSize: as.w(12),
                      color: AppColors.grey1,
                    ),
                  ],
                ),
              ),
              if (mapController.isLoading)
                SizedBox(
                  width: as.w(20),
                  height: as.h(20),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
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
          _buildEmergencyButton(as),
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
        Get.toNamed('/sos');
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: as.w(20), vertical: as.h(12)),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(as.w(25)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning, color: AppColors.white, size: as.w(18)),
            SizedBox(width: as.w(8)),
            AppText(
              text: 'SOS',
              fontSize: as.w(14),
              fontWeight: FontWeight.bold,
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
