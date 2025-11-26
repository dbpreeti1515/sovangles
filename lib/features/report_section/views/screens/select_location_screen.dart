// ignore_for_file: use_build_context_synchronously

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:sovangels/features/report_section/controller/select_location_controller.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class SelectLocationScreen extends StatefulWidget {
  final bool metroOnly;

  const SelectLocationScreen({super.key, this.metroOnly = false});

  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  late final SelectLocationController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(SelectLocationController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<SelectLocationController>()) {
      Get.delete<SelectLocationController>();
    }
    super.dispose();
  }

  bool _isMetroPrediction(Prediction prediction) {
    if (!widget.metroOnly) return true;
    final desc = (prediction.description ?? '').toLowerCase();
    if (desc.isEmpty) return false;

    const keywords = [
      // universal
      "metro",
      "train station",
      "railway station",
      "subway",
      "underground",
      "metro station",
      "subway station",
      "transit station",
      "public transit",
      "rail station",
      "metro stop",
      "metro entrance",
      "subway entrance",

      // specific variations
      "train stop",
      "rail stop",
      "underground station",
      "tube station",

      // spain (ES)
      "estación de metro",
      "estación",
      "parada de metro",
      "estación de tren",
      "metro de madrid",
      "metro de barcelona",

      // france (FR)
      "gare",
      "gare métro",
      "station métro",
      "métro paris",
      "station de métro",
      "gare ferroviaire",

      // usa (USA)
      "subway NYC",
      "MTA",
      "BART station",
      "metro washington",
      "metro station DC",
      "light rail station",
      "commuter rail station",
    ];

    return keywords.any((keyword) => desc.contains(keyword));
  }

  @override
  Widget build(BuildContext context) {
    log(
      "------------------------------------------------------${widget.metroOnly}",
    );
    final sizer = AppSizer(context);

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
                      onTap: () => context.pop(),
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
                        onChanged: controller.fetchPredictions,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: AppStrings.chooseYourLocation(context),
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
              ListTile(
                onTap: () async {
                  final selectedLocation = await controller
                      .requestLocationPermission();
                  if (selectedLocation != null && selectedLocation.isNotEmpty) {
                    if (context.canPop()) {
                      context.pop(selectedLocation);
                    }
                  }
                },
                leading: SvgPicture.asset(AppSvgs.currentLocation),
                title: AppText(
                  text: AppStrings.chooseCurrentLocation(context),
                  fontSize: sizer.w(16),
                  fontWeight: FontWeight.w500,
                ),
              ),
              widget.metroOnly
                  ? SizedBox.shrink()
                  : ListTile(
                      onTap: () async {
                        // await controller.shareCurrentLocationToWhatsApp();
                      },
                      leading: SvgPicture.asset(AppSvgs.chooseOnMapIcon),
                      title: AppText(
                        text: AppStrings.chooseOnMap(context),
                        fontSize: sizer.w(16),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
              Obx(() {
                // Apply filter when metroOnly = true
                final filteredList = widget.metroOnly
                    ? controller.predictions.where(_isMetroPrediction).toList()
                    : controller.predictions;

                if (filteredList.isEmpty &&
                    controller.searchController.text.isNotEmpty) {
                  return ListTile(
                    leading: Icon(Icons.location_off),
                    title: AppText(
                      text: AppStrings.chooseOnMap(context),
                      fontSize: sizer.w(16),
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }
                // CircleAvatar(
                //   backgroundColor: AppColors.gre,
                //   radius: sizer.w(16),
                //   child: Icon(Icons.location_off),
                // ),
                // SizedBox(width: sizer.w(12)),
                // Expanded(
                //   child: AppText(
                //     text: widget.metroOnly
                //         ? "No Metro Stations Found"
                //         : "No Results Found",
                //     fontSize: sizer.w(14),
                //     color: AppColors.greyText6,
                //     fontWeight: FontWeight.w500,
                //   ),
                // ),
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredList.length,
                  separatorBuilder: (_, __) =>
                      Divider(color: AppColors.greyBorder),
                  itemBuilder: (context, index) {
                    final p = filteredList[index];

                    return InkWell(
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        controller.searchController.text = p.description ?? "";
                        if (context.canPop()) {
                          context.pop(p.description);
                        }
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

              // ListView.separated(
              //   separatorBuilder: (context, index) {
              //     return Divider(color: AppColors.greyBorder, height: 1);
              //   },
              //   itemCount: 3,
              //   shrinkWrap: true,
              //   physics: NeverScrollableScrollPhysics(),
              //   padding: EdgeInsets.zero,
              //   itemBuilder: (context, index) {
              //     return ListTile(
              //       leading: SvgPicture.asset(AppSvgs.historyIcon),
              //       title: AppText(
              //         text: 'London, UK',
              //         fontSize: sizer.w(16),
              //         fontWeight: FontWeight.w500,
              //         color: AppColors.shelterBlack,
              //       ),
              //       subtitle: AppText(
              //         text: '12:00 PM, 18th November 2025',
              //         fontSize: sizer.w(12),
              //         fontWeight: FontWeight.w400,
              //         color: AppColors.shelterGrey,
              //       ),
              //     );
              //   },
              // ),

              // SizedBox(height: sizer.h(20)),

              // AppText(
              //   text: AppStrings.moreFromRecentHistory(context),
              //   fontSize: sizer.w(12),
              //   fontWeight: FontWeight.w600,
              //   color: AppColors.blueText5,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
