import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sovangels/features/report_section/controller/select_location_on_map_controller.dart';
import 'package:sovangels/features/sos_section/controllers/sos_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class ChooseLocationMapScreen extends StatelessWidget {
  const ChooseLocationMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    final controller = Get.put(SelectLocationOnMapController());
    final sosController = Get.put(SosController());

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.white1,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.black,
            size: sizer.w(24),
          ),
          onPressed: () {
            if (context.canPop()) context.pop();
          },
        ),
        title: AppText(
          text: AppStrings.chooseOnMap(context),
          fontSize: sizer.w(18),
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Google Map
                Obx(() {
                  final initialLocation =
                      controller.userLocation.value ??
                      SelectLocationOnMapController.defaultLocation;

                  return GoogleMap(
                    onMapCreated: (GoogleMapController mapController) {
                      controller.setMapController(mapController);
                    },
                    initialCameraPosition: CameraPosition(
                      target: initialLocation,
                      zoom: 16.0,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    compassEnabled: true,
                    mapToolbarEnabled: false,
                    onCameraMove: controller.onCameraMove,
                    onCameraIdle: controller.onCameraIdle,
                    markers: const <Marker>{},
                  );
                }),

                // Fixed center pin
                IgnorePointer(
                  child: Center(
                    child: SvgPicture.asset(
                      AppSvgs.locationRoutelack,
                      width: sizer.w(44),
                      height: sizer.w(44),
                      colorFilter: ColorFilter.mode(
                        AppColors.red,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),

                // Loading overlay
                Positioned(
                  bottom: sizer.h(20),
                  right: sizer.w(16),
                  child: GestureDetector(
                    onTap: controller.moveToCurrentLocation,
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
                      child: Icon(
                        Icons.my_location,
                        color: AppColors.primary,
                        size: sizer.w(20),
                      ),
                    ),
                  ),
                  // child: GestureDetector(
                  //   onTap: controller.moveToCurrentLocation,
                  //   child: Container(
                  //     width: sizer.w(44),
                  //     height: sizer.w(44),
                  //     decoration: BoxDecoration(
                  //       color: AppColors.white,
                  //       shape: BoxShape.circle,
                  //       boxShadow: [
                  //         BoxShadow(
                  //           color: AppColors.black.withValues(alpha: 0.2),
                  //           blurRadius: 6,
                  //         ),
                  //       ],
                  //     ),
                  //     child: const Icon(
                  //       Icons.my_location,
                  //       color: AppColors.black,
                  //     ),
                  //   ),
                  // ),
                ),
              ],
            ),
          ),
          Obx(() {
            if (controller.isLoading.value) {
              return Container(
                color: AppColors.white.withValues(alpha: 0.7),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            return const SizedBox.shrink();
          }),

          // Bottom container with address and confirm button
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(sizer.w(20)),
                topRight: Radius.circular(sizer.w(20)),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                // padding: EdgeInsets.all(sizer.w(16)),
                padding: sosController.isSnackBarActive.value
                    ? EdgeInsets.only(
                        top: sizer.h(16),
                        left: sizer.w(16),
                        right: sizer.w(16),
                        bottom: sizer.h(70),
                      )
                    : EdgeInsets.all(sizer.w(16)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Address display
                    Obx(() {
                      if (controller.isGeocoding.value) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            vertical: sizer.h(12),
                            horizontal: sizer.w(16),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.grey2,
                            borderRadius: BorderRadius.circular(sizer.w(12)),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: sizer.w(16),
                                height: sizer.w(16),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.black1,
                                  ),
                                ),
                              ),
                              SizedBox(width: sizer.w(12)),
                              AppText(
                                text: 'Getting address...',
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w500,
                                color: AppColors.shelterGrey,
                              ),
                            ],
                          ),
                        );
                      }

                      if (controller.selectedAddress.value.isEmpty) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            vertical: sizer.h(12),
                            horizontal: sizer.w(16),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.grey2,
                            borderRadius: BorderRadius.circular(sizer.w(12)),
                          ),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                AppSvgs.locationOnIcon,
                                width: sizer.w(20),
                                colorFilter: ColorFilter.mode(
                                  AppColors.shelterGrey,
                                  BlendMode.srcIn,
                                ),
                              ),
                              SizedBox(width: sizer.w(12)),
                              Expanded(
                                child: AppText(
                                  text:
                                      'Move the map to select a location. The pin stays fixed.',
                                  fontSize: sizer.w(14),
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.shelterGrey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Container(
                        padding: EdgeInsets.symmetric(
                          vertical: sizer.h(12),
                          horizontal: sizer.w(16),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey2,
                          borderRadius: BorderRadius.circular(sizer.w(12)),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              AppSvgs.locationOnIcon,
                              width: sizer.w(20),
                              colorFilter: ColorFilter.mode(
                                AppColors.black1,
                                BlendMode.srcIn,
                              ),
                            ),
                            SizedBox(width: sizer.w(12)),
                            Expanded(
                              child: AppText(
                                text: controller.selectedAddress.value,
                                fontSize: sizer.w(14),
                                fontWeight: FontWeight.w500,
                                color: AppColors.black1,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    Obx(() {
                      if (!controller.isLocationInCountry.value &&
                          controller.selectedAddress.value.isNotEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(top: sizer.h(8)),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.red,
                                size: sizer.w(16),
                              ),
                              SizedBox(width: sizer.w(8)),
                              Expanded(
                                child: AppText(
                                  text:
                                      'Location outside your current country is not allowed.',
                                  fontSize: sizer.w(12),
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    SizedBox(height: sizer.h(16)),

                    // Confirm button
                    Obx(() {
                      final isEnabled = controller.hasSelectedLocation;
                      return ReusableButton(
                        text: AppStrings.confirmLocation(context),
                        onTap: isEnabled
                            ? () {
                                final locationData = controller
                                    .confirmLocation();
                                if (locationData != null) {
                                  if (context.canPop()) {
                                    context.pop(locationData);
                                  }
                                }
                              }
                            : null,
                        textColor: AppColors.white,
                        buttonColor: isEnabled
                            ? AppColors.goldenAmber
                            : AppColors.greyText4,
                        borderRadius: sizer.w(12),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
