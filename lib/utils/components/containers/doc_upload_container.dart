import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/dashed_border/dashed_border.dart';

class DocUploadContainer extends StatelessWidget {
  final AppSizer sizer;
  final String title;
  const DocUploadContainer({
    super.key,
    required this.sizer,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: title,
          fontSize: sizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: sizer.w(9)),
        // Obx(() {
        //   final imagePath = controller.selectedImagePath.value;
        //   return
        GestureDetector(
          onTap: () {},
          child: Container(
            width: double.infinity,
            height: mq.height * 0.1,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(sizer.w(12)),
            ),
            child: CustomPaint(
              painter: DashedBorderPainter(
                color: Colors.grey.shade400,
                strokeWidth: mq.width * 0.005,
                dashWidth: mq.width * 0.01,
                dashSpace: mq.width * 0.01,
                radius: mq.width * 0.015,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(AppSvgs.uploadDoc),
                  SizedBox(height: sizer.w(3)),
                  AppText(
                    text: AppStrings.uploadPhotoOfId(context),
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.greyText4,
                  ),
                ],
              ),
            ),
          ),
        ),
        // }),
        SizedBox(height: sizer.w(10)),
        Row(
          children: [
            Icon(Icons.info, color: AppColors.greyText4, size: sizer.w(16)),
            SizedBox(width: sizer.w(2)),
            AppText(
              text: AppStrings.acceptedFormat(context),
              fontSize: sizer.w(12),
              fontWeight: FontWeight.w400,
              color: AppColors.greyText4,
            ),
            SizedBox(width: sizer.w(18)),
            Icon(
              Icons.edit_document,
              color: AppColors.greyText4,
              size: sizer.w(16),
            ),
            SizedBox(width: sizer.w(2)),
            SizedBox(
              width: sizer.w(100),
              child: AppText(
                text: AppStrings.maxSize(context),
                fontSize: sizer.w(12),
                fontWeight: FontWeight.w400,
                color: AppColors.greyText4,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
