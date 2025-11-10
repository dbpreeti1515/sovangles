import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/routes_section/views/widgets/address_option_card.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';
import 'package:sovangels/utils/routes/app_constants.dart';

class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    var mq = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(sizer.h(80)),
        child: Container(
          padding: EdgeInsets.only(top: sizer.h(55), bottom: sizer.h(12)),

          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(sizer.w(20)),
              bottomRight: Radius.circular(sizer.w(20)),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withAlpha((.2 * 255).round()),
                blurRadius: 10,
                offset: Offset(0, .5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                text: AppStrings.findTheSafestRoute(context),
                fontSize: sizer.w(20),
                fontWeight: FontWeight.w500,
                color: AppColors.black1,
              ),
              SizedBox(height: sizer.h(5)),
              // Subtitle
              AppText(
                text: AppStrings.trackYourContributionsAndSafetyImpact(context),
                color: AppColors.grey1,
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w400,
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: sizer.w(20)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: sizer.h(16)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(sizer.w(25)),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(sizer.w(7)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha((.1 * 255).round()),
                    blurRadius: sizer.w(6),
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(
                        Icons.radio_button_unchecked,
                        color: AppColors.black1.withAlpha((.8 * 255).round()),
                        size: sizer.w(20),
                      ),
                      // Dotted line
                      SizedBox(
                        height: mq.height * 0.04,
                        child: CustomPaint(
                          painter: DashedBorderPainter(
                            color: AppColors.greyText,
                            strokeWidth: mq.width * 0.005,
                            dashWidth: mq.width * 0.012,
                            dashSpace: mq.width * 0.025,
                            radius: mq.width * 0.015,
                          ),
                        ),
                      ),
                      // End pin
                      SvgPicture.asset(
                        AppSvgs.routeLocation,
                        width: sizer.w(20),
                        height: sizer.h(20),
                      ),
                    ],
                  ),
                  SizedBox(width: mq.width * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppText(
                              text: AppStrings.yourLocation(context),
                              fontSize: sizer.w(14),
                              fontWeight: FontWeight.w500,
                              color: AppColors.blueText3,
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_outward_rounded,
                              color: Colors.grey,
                              size: 18,
                            ),
                          ],
                        ),
                        Divider(
                          color: Colors.grey.shade300,
                          thickness: sizer.w(2),
                          height: mq.height * 0.03,
                        ),
                        AppText(
                          text: "Westheimer Rd. Santa Ana",
                          fontSize: sizer.w(14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.black1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: sizer.h(16)),
            AddressOptionCard(
              image: AppSvgs.homeRouute,
              title: AppStrings.home(context),
              subtitle: "4517 Washington Ave. Manchester, Kentucky",
              onTap: () {
                print("Home tapped");
              },
            ),
            AddressOptionCard(
              image: AppSvgs.locationRoutelack,
              title: "Choose on map",
              onTap: () {
                context.push(AppConstants.chooseOnMapRoute);
              },
            ),
          ],
        ),
      ),
    );
  }
}
