import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/controllers/reports_controller.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/widgets/dashed_border.dart';

class PhotoEvidencePicker extends StatelessWidget {
  final ReportsController controller;
  final AppSizer sizer;

  const PhotoEvidencePicker({
    super.key,
    required this.controller,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.photoEvidenceOptional,
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
        SizedBox(height: sizer.w(4)),
        // Obx(() {
        //   final imagePath = controller.selectedImagePath.value;
        //   return
        GestureDetector(
          onTap: () {},
          child: Container(
            height: mq.height * 0.1,
            decoration: BoxDecoration(
              color: AppColors.grey2,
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,

                children: [
                  SvgPicture.asset(AppSvgs.addPhotoIcon),
                  SizedBox(width: sizer.w(10)),
                  AppText(
                    text: AppStrings.addPhoto,
                    fontSize: sizer.w(14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.greyText,
                  ),
                ],
              ),
            ),
          ),
        ),
        // }),
      ],
    );
  }
}
