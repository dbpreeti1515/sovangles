import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:lottie/lottie.dart';
import 'package:sovangels/features/home_section/widgets/alert_bottomsheet.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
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
    final SosController sosController = Get.put(SosController());
    AppSizer sizer = AppSizer(context);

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
          _buildFloatingControls(sizer, mapController, context, sosController),
        ],
      ),
      // ),
    );
  }

  Widget _buildFloatingControls(
    AppSizer sizer,
    MapController mapController,
    BuildContext context,
    SosController sosController,
  ) {
    return SafeArea(
      child: Column(
        children: [
          _buildLocationInfo(sizer, mapController, context, sosController),
          const Spacer(),
          // Bottom controls
          _buildBottomControls(sizer, mapController),
        ],
      ),
    );
  }

  Widget _buildLocationInfo(
    AppSizer sizer,
    MapController mapController,
    BuildContext context,
    SosController sosController,
  ) {
    return Padding(
      padding: EdgeInsets.all(sizer.w(16)),
      child: Column(
        spacing: sizer.h(16),
        children: [
          Container(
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
                Icon(Icons.search, color: AppColors.primary, size: sizer.w(20)),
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
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                sosController.isSnackBarActive.value
                    ? const SizedBox.shrink()
                    : _buildEmergencyButton(sizer, context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(AppSizer sizer, MapController mapController) {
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
                'My Location',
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
              text: AppStrings.nearbyAlerts,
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
