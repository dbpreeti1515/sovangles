import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class AnonymousInfoBox extends StatelessWidget {
  final AppSizer sizer;

  const AnonymousInfoBox({super.key, required this.sizer});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.greenContainer,
        borderRadius: BorderRadius.circular(sizer.w(12)),
        border: Border.all(color: AppColors.greenContainerBorder, width: 2),
      ),
      child: Padding(
        padding: EdgeInsets.all(sizer.w(12)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circle with shield icon, vertically aligned
            SvgPicture.asset(
              AppSvgs.shieldIcon,
              width: sizer.w(10),
              colorFilter: ColorFilter.mode(
                AppColors.greenContainerText,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: sizer.w(8)),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: AppStrings.anonymousAndSecure(context),
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.greenContainerText,
                  ),
                  SizedBox(height: sizer.h(4)),
                  AppText(
                    text: AppStrings.anonymousAndSecureDesc(context),
                    fontSize: sizer.w(12),
                    fontWeight: FontWeight.w400,
                    color: AppColors.greenContainerText,
                    maxLines: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
