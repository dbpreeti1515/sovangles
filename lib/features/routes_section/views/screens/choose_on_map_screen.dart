import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_image_png.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class ChooseOnMapScreen extends StatelessWidget {
  const ChooseOnMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        centerTitle: true,
        scrolledUnderElevation: 0.0,
        backgroundColor: AppColors.white1,
        title: Column(
          children: [
            AppText(
              text: AppStrings.chooseOnMap(context),
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
            AppText(
              text: AppStrings.dragTheMap(context),
              fontSize: sizer.w(12),
              fontWeight: FontWeight.w400,
              color: AppColors.grey1,
            ),
          ],
        ),
      ),

      body: SizedBox(
        width: double.infinity,
        child: Image.asset(AppImagesPng.mapImage, fit: BoxFit.fitWidth),
      ),

      bottomNavigationBar: Container(
        width: double.infinity,
        height: sizer.h(250),
        decoration: BoxDecoration(color: AppColors.white),
        padding: EdgeInsets.symmetric(
          horizontal: sizer.w(16),
          vertical: sizer.h(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  AppSvgs.locationRoutelack,
                  colorFilter: ColorFilter.mode(AppColors.red, BlendMode.srcIn),
                  width: sizer.w(24),
                  height: sizer.h(24),
                ),
                SizedBox(width: sizer.w(8)),
                AppText(
                  text: "Dropeed in",
                  fontSize: sizer.w(16),
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
                Spacer(),
                Icon(Icons.keyboard_arrow_right_outlined , size: sizer.w(30),),
              ],
            ),
            Divider(
              color: AppColors.greyBorder,
              thickness: sizer.w(2),
            )
          ],
        ),
      ),
    );
  }
}
