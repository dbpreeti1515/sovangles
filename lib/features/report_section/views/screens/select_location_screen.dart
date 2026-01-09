// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:sovangels/features/report_section/controller/select_location_controller.dart';
import 'package:sovangels/features/report_section/models/location_data.dart';
import 'package:sovangels/utils/components/loader/loading_text.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class SelectLocationScreen extends StatefulWidget {
  final bool metroOnly;

  const SelectLocationScreen({super.key, this.metroOnly = false});

  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  // Controller is provided by GetX. Do NOT delete it here.
  final SelectLocationController controller = Get.put(
    SelectLocationController(),
  );

  @override
  void initState() {
    super.initState();
    if (widget.metroOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchNearbyMetros();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    log("--------- metroOnly: ${widget.metroOnly}");

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sizer.w(16)),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(sizer.w(104)),
                  color: AppColors.locaionWhite,
                ),
                padding: EdgeInsets.symmetric(horizontal: sizer.w(12)),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (context.canPop()) context.pop();
                      },
                      child: Icon(
                        Icons.arrow_back,
                        color: AppColors.black,
                        size: sizer.w(20),
                      ),
                    ),
                    SizedBox(width: sizer.w(10)),
                    Expanded(
                      child: TextField(
                        controller: controller.searchController,
                        onChanged: (value) => controller.fetchPredictions(
                          value,
                          metroOnly: widget.metroOnly,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: widget.metroOnly
                              ? AppStrings.searchMetroStation(context)
                              : AppStrings.chooseYourLocation(context),
                        ),
                        style: GoogleFonts.montserrat(
                          fontSize: sizer.w(18),
                          color: AppColors.greyText6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: sizer.w(12),
          vertical: sizer.h(16),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              widget.metroOnly
                  ? SizedBox.shrink()
                  : Obx(
                      () => ListTile(
                        onTap: () async {
                          final selected = await controller
                              .requestLocationPermission();
                          if (selected != null) {
                            if (context.canPop()) context.pop(selected);
                          }
                        },
                        leading: SvgPicture.asset(AppSvgs.currentLocation),
                        title: controller.isLoading.value
                            ? LoadingDots()
                            : AppText(
                                text: AppStrings.chooseCurrentLocation(context),
                                fontSize: sizer.w(16),
                                fontWeight: FontWeight.w500,
                              ),
                      ),
                    ),

              // CHOOSE ON MAP
              widget.metroOnly
                  ? SizedBox.shrink()
                  : ListTile(
                      onTap: () async {
                        final selectedLocation = await context
                            .push<LocationData?>(AppConstants.chooseOnMapRoute);

                        if (selectedLocation != null &&
                            selectedLocation.name.trim().isNotEmpty) {
                          controller.searchController.text = selectedLocation
                              .name
                              .trim();

                          if (context.canPop()) {
                            context.pop(selectedLocation);
                          }
                        }
                      },
                      leading: SvgPicture.asset(AppSvgs.chooseOnMapIcon),
                      title: AppText(
                        text: AppStrings.chooseOnMap(context),
                        fontSize: sizer.w(16),
                        fontWeight: FontWeight.w500,
                      ),
                    ),

              // SEARCH RESULTS
              Obx(() {
                final List<Prediction> list = controller.predictions;

                if (list.isEmpty &&
                    controller.searchController.text.isNotEmpty) {
                  return ListTile(
                    leading: Icon(Icons.location_off),
                    title: AppText(
                      text: AppStrings.noResultsFound(context),
                      fontSize: sizer.w(16),
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }

                if (widget.metroOnly &&
                    controller.isLoading.value &&
                    list.isEmpty) {
                  return SizedBox(
                    height: sizer.h(500),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.goldenAmber,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: list.length,
                  separatorBuilder: (_, __) =>
                      Divider(color: AppColors.greyBorder),
                  itemBuilder: (context, index) {
                    final Prediction p = list[index];

                    return InkWell(
                      onTap: () async {
                        FocusScope.of(context).unfocus();
                        controller.searchController.text = p.description ?? "";

                        // Fetch place details to get lat/lng
                        if (p.placeId != null && p.placeId!.isNotEmpty) {
                          final placeDetails = await controller.getPlaceDetails(
                            p.placeId!,
                          );
                          if (placeDetails != null) {
                            if (context.canPop()) context.pop(placeDetails);
                          } else {
                            // Fallback: return location name only if place details fail
                            if (context.canPop()) {
                              context.pop(
                                LocationData(
                                  name: p.description ?? "",
                                  latitude: 0.0,
                                  longitude: 0.0,
                                ),
                              );
                            }
                          }
                        } else {
                          // No place_id available, return with name only
                          if (context.canPop()) {
                            context.pop(
                              LocationData(
                                name: p.description ?? "",
                                latitude: 0.0,
                                longitude: 0.0,
                              ),
                            );
                          }
                        }
                        // DON'T delete controller here
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: sizer.h(12),
                          horizontal: sizer.w(16),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              AppSvgs.locationOnIcon,
                              width: sizer.w(20),
                              height: sizer.w(20),
                              colorFilter: ColorFilter.mode(
                                AppColors.greyText,
                                BlendMode.srcIn,
                              ),
                            ),
                            SizedBox(width: sizer.w(12)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    text:
                                        p.structuredFormatting?.mainText ?? "",
                                    fontSize: sizer.w(14),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  SizedBox(height: sizer.h(4)),
                                  AppText(
                                    text:
                                        p.structuredFormatting?.secondaryText ??
                                        p.description ??
                                        "",
                                    fontSize: sizer.w(11),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
