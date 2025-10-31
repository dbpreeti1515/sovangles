import 'package:flutter/material.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';

class DescriptionField extends StatelessWidget {
  final ReportsController controller;
  final AppSizer sizer;

  const DescriptionField({super.key, required this.controller, required this.sizer});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.description,
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w500,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: sizer.w(4)),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(sizer.w(12)),
            border: Border.all(
              color: AppColors.white2,
              width: 1,
            ),
          ),
          child: TextField(
            minLines: 3,
            maxLines: 5,
            controller: TextEditingController(
              text: controller.description.value,
            ),
            onChanged: (value) => controller.setDescription(value),
            style: TextStyle(
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w400,
              color: AppColors.black,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.provideDetailsAboutWhatHappened,
              hintStyle: TextStyle(
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w400,
                color: AppColors.grey1,
              ),
              contentPadding: EdgeInsets.all(sizer.w(16)),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}


