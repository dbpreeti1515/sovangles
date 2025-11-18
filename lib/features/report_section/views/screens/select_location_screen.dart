import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class SelectLocationScreen extends StatelessWidget {
  const SelectLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    child: GooglePlaceAutoCompleteTextField(
                      textEditingController: TextEditingController(),
                      googleAPIKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
                      boxDecoration: BoxDecoration(),
                      containerHorizontalPadding: 0,

                      inputDecoration: InputDecoration(
                        hintText: AppStrings.chooseYourLocation(context),
                        border: InputBorder.none,
                        hintStyle: GoogleFonts.montserrat(
                          color: AppColors.greyText6,
                          fontSize: sizer.w(18),
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.none,
                        ),
                      ),

                      itemBuilder: (context, index, Prediction prediction) {
                        return Column(
                          children: [
                            InkWell(
                              onTap: () {
                                FocusScope.of(context).unfocus();
                              },
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.symmetric(
                                  vertical: sizer.h(12),
                                  horizontal: sizer.w(16),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      AppSvgs.locationOnIcon,
                                      width: sizer.w(20),
                                      height: sizer.w(20),
                                      color: AppColors.greyText,
                                    ),

                                    SizedBox(width: sizer.w(12)),

                                    // Title & Subtitle
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Title (first part before comma)
                                          AppText(
                                            text:
                                                (prediction
                                                            .structuredFormatting
                                                            ?.mainText ??
                                                        "")
                                                    .trim(),
                                            color: AppColors.blackText,
                                            fontSize: sizer.w(14),
                                            fontWeight: FontWeight.w600,
                                          ),

                                          SizedBox(height: sizer.h(4)),

                                          // Subtitle (rest of description)
                                          AppText(
                                            text:
                                                (prediction
                                                            .structuredFormatting
                                                            ?.secondaryText ??
                                                        prediction
                                                            .description ??
                                                        "")
                                                    .trim(),
                                            color: AppColors.greyText,
                                            fontSize: sizer.w(11),
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Divider
                            Container(
                              height: 1,
                              width: double.infinity,
                              color: AppColors.grey2,
                            ),
                          ],
                        );
                      },

                      debounceTime: 400,
                      isLatLngRequired: true,
                      isCrossBtnShown: true,
                      textInputAction: TextInputAction.next,

                      getPlaceDetailWithLatLng: (prediction) {},
                      itemClick: (prediction) {
                        FocusScope.of(context).unfocus();
                      },
                    ),
                  ),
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
