import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_gifImage.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MapController mapController = Get.put(MapController());
    AppSizer as = AppSizer(context);

    if (mapController.mapController == null) {
      mapController.setMapController(flutter_map.MapController());
    }

    return Scaffold(
      backgroundColor: AppColors.white1,
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child: Image.asset(AppImagesPng.mapImage, fit: BoxFit.cover),
          ),
          // Floating controls
          _buildFloatingControls(as, mapController),
        ],
      ),
      // ),
    );
  }

  Widget _buildFloatingControls(AppSizer as, MapController mapController) {
    return SafeArea(
      child: Column(
        children: [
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
      child: Column(
        spacing: as.h(16),
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(as.w(16)),
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha((0.95 * 255).round()),
              borderRadius: BorderRadius.circular(as.w(12)),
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
                Icon(Icons.search, color: AppColors.primary, size: as.w(20)),
                SizedBox(width: as.w(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: 'Where to?',
                        fontSize: as.w(14),
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(
                  AppSvgs.microphoneIcon,
                  width: as.w(20),
                  height: as.h(20),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [_buildEmergencyButton(as)],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(AppSizer as, MapController mapController) {
    return Padding(
      padding: EdgeInsets.all(as.w(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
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
