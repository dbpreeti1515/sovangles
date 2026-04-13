import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

Widget buildRouteDetailsBottomSheet(
  BuildContext context,
  MapController mapController,
) {
  final AppSizer sizer = AppSizer(context);
  final screenHeight = MediaQuery.of(context).size.height;

  final DraggableScrollableController sheetController =
      DraggableScrollableController();
  final LanguageController languageController = Get.find<LanguageController>();

  return Positioned.fill(
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Obx(() {
        final bool hasRoutes = mapController.basePolylines.isNotEmpty;
        // final bool canStart = mapController.canPressStart;

        final bool showRealTime =
            mapController.realTimeDistance.value.isNotEmpty &&
            mapController.realTimeDuration.value.isNotEmpty;

        final bool showEstimate =
            mapController.routeDistance.value.isNotEmpty &&
            mapController.routeDuration.value.isNotEmpty;

        final double initialSize = hasRoutes ? 0.3 : 0.15;

        return SizedBox(
          height: screenHeight,
          child: DraggableScrollableSheet(
            controller: sheetController,
            initialChildSize: initialSize,
            minChildSize: 0.15,
            maxChildSize: 0.37,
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
                  // bottom: true,
                  child: Column(
                    children: [
                      /// Drag handle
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

                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: sizer.w(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(() {
                                  final bool isRoutesActiveInHome =
                                      mapController
                                          .showRoutesInHomeScreen
                                          .value;
                                  // final bool isEditing =
                                  //     mapController.isEditingFromHome.value;

                                  // Hide only if routes are active in home AND not editing
                                  if (isRoutesActiveInHome) {
                                    return const SizedBox.shrink();
                                  }

                                  return Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          _buildCompactTravelModeButton(
                                            sizer: sizer,
                                            icon: Icons.directions_bike,
                                            label: AppStrings.cycling(context),
                                            isSelected:
                                                mapController
                                                    .selectedVehicle
                                                    .value ==
                                                TravelMode.twoWheeler,
                                            onTap: () async {
                                              mapController
                                                      .selectedVehicle
                                                      .value =
                                                  TravelMode.twoWheeler;
                                              await mapController.getAllRoutes(
                                                context,
                                              );
                                            },
                                          ),
                                          _buildCompactTravelModeButton(
                                            sizer: sizer,
                                            icon: Icons.directions_walk,
                                            label: AppStrings.walking(context),
                                            isSelected:
                                                mapController
                                                    .selectedVehicle
                                                    .value ==
                                                TravelMode.walking,
                                            onTap: () async {
                                              mapController
                                                      .selectedVehicle
                                                      .value =
                                                  TravelMode.walking;
                                              await mapController.getAllRoutes(
                                                context,
                                              );
                                            },
                                          ),

                                          Obx(() {
                                            final currentLocale =
                                                languageController
                                                    .appLocale
                                                    .value
                                                    .languageCode;
                                            return Expanded(
                                              child: AppButton(
                                                text: AppStrings.start(context),
                                                onPressed:
                                                    mapController
                                                        .isRouteLoading
                                                        .value
                                                    ? null
                                                    : () async {
                                                        mapController
                                                                .userPressedStart
                                                                .value =
                                                            true;

                                                        mapController
                                                                .showRoutesInHomeScreen
                                                                .value =
                                                            true;

                                                        mapController
                                                                .isEditingFromHome
                                                                .value =
                                                            false;

                                                        // Navigate to home screen
                                                        if (context.mounted) {
                                                          context.go(
                                                            AppConstants
                                                                .bottomBarRoute,
                                                          );
                                                        }
                                                      },
                                                color:
                                                    mapController
                                                        .isRouteLoading
                                                        .value
                                                    ? AppColors.greyText4
                                                    : AppColors.primary,
                                                textColor: AppColors.white,
                                                fontSize: currentLocale == 'en'
                                                    ? sizer.w(14)
                                                    : sizer.w(10),
                                                borderRadius: sizer.w(10),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                      SizedBox(height: sizer.h(16)),
                                    ],
                                  );
                                }),

                                /// ---------------- ROUTE OPTIONS ----------------
                                /// Show whenever at least one route exists.
                                /// (If API returns only 1 route, we still want to show "Fastest/Safest" label.)
                                if (mapController.availableRouteIds.isNotEmpty)
                                  Obx(() {
                                    final selectedId =
                                        mapController.selectedRouteId.value;
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: mapController
                                            .availableRouteIds
                                            .map((id) {
                                              final details = mapController
                                                  .routeDetails[id];
                                              final isSelected =
                                                  selectedId == id;

                                              final labelText =
                                                  (details?['label']
                                                          ?.toString()
                                                          .trim()
                                                          .isNotEmpty ??
                                                      false)
                                                  ? details!['label']!
                                                  : (id ==
                                                            mapController
                                                                .availableRouteIds
                                                                .first
                                                        ? 'Fastest'
                                                        : 'Balanced');

                                              final durationText =
                                                  (details?['duration']
                                                          ?.toString()
                                                          .trim()
                                                          .isNotEmpty ??
                                                      false)
                                                  ? details!['duration']!
                                                  : '';

                                              return Padding(
                                                padding: EdgeInsets.only(
                                                  right: sizer.w(8),
                                                ),
                                                child: ChoiceChip(
                                                  selected: isSelected,
                                                  onSelected: (_) =>
                                                      mapController.selectRoute(
                                                        id,
                                                      ),
                                                  selectedColor:
                                                      AppColors.primary,
                                                  backgroundColor:
                                                      AppColors.grey2,
                                                  checkmarkColor:
                                                      AppColors.white,
                                                  label: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      AppText(
                                                        text: labelText,
                                                        fontSize: sizer.w(10),
                                                        color: isSelected
                                                            ? AppColors.white
                                                            : AppColors.black,
                                                      ),
                                                      if (durationText
                                                          .isNotEmpty)
                                                        AppText(
                                                          text: durationText,
                                                          fontSize: sizer.w(10),
                                                          color: isSelected
                                                              ? AppColors.white
                                                              : AppColors.black,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            })
                                            .toList(),
                                      ),
                                    );
                                  }),

                                SizedBox(height: sizer.h(16)),

                                /// ---------------- REAL-TIME INFO (TOP) ----------------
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
                                                fontSize: sizer.w(12),
                                                color: AppColors.greyText,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              SizedBox(height: sizer.h(4)),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.access_time,
                                                    size: sizer.w(16),
                                                    color: AppColors.primary,
                                                  ),
                                                  SizedBox(width: sizer.w(6)),
                                                  AppText(
                                                    text: mapController
                                                        .realTimeDuration
                                                        .value,
                                                    fontSize: sizer.w(14),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  SizedBox(width: sizer.w(12)),
                                                  Icon(
                                                    Icons.straighten,
                                                    size: sizer.w(16),
                                                    color: AppColors.primary,
                                                  ),
                                                  SizedBox(width: sizer.w(6)),
                                                  AppText(
                                                    text: mapController
                                                        .realTimeDistance
                                                        .value,
                                                    fontSize: sizer.w(14),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                if (showRealTime && showEstimate)
                                  SizedBox(height: sizer.h(12)),

                                if (showEstimate)
                                  Padding(
                                    padding: EdgeInsets.all(sizer.w(12)),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.route,
                                          size: sizer.w(20),
                                          color: AppColors.greyText,
                                        ),
                                        SizedBox(width: sizer.w(12)),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AppText(
                                              text: AppStrings.routeEstimate(
                                                context,
                                              ),
                                              fontSize: sizer.w(12),
                                              color: AppColors.greyText,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            Row(
                                              children: [
                                                AppText(
                                                  text: mapController
                                                      .routeDuration
                                                      .value,
                                                  fontSize: sizer.w(14),
                                                  color: AppColors.greyText,
                                                ),
                                                SizedBox(width: sizer.w(12)),
                                                Icon(
                                                  Icons.straighten,
                                                  size: sizer.w(16),
                                                  color: AppColors.primary,
                                                ),
                                                SizedBox(width: sizer.w(6)),

                                                AppText(
                                                  text: mapController
                                                      .routeDistance
                                                      .value,
                                                  fontSize: sizer.w(14),
                                                  color: AppColors.greyText,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                SizedBox(height: sizer.h(24)),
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
        );
      }),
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
        margin: EdgeInsets.symmetric(horizontal: sizer.w(8)),
        padding: EdgeInsets.symmetric(
          vertical: sizer.h(8),
          horizontal: sizer.w(4),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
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
