import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';

class MetroLocationChip extends StatelessWidget {
  final String label;
  final ReportsController controller;
  final AppSizer sizer;

  const MetroLocationChip({
    super.key,
    required this.label,
    required this.controller,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.isMetroLocationSelected(label);
      return GestureDetector(
        onTap: () => controller.toggleMetroLocation(label),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(15),
            vertical: sizer.h(12),
          ),
          height: sizer.w(43),
          width: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.goldenAmber : AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(8)),
          ),
          child: AppText(
            text: label,
            fontSize: sizer.w(14),
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.white : AppColors.primary,
            maxLines: 1,
          ),
        ),
      );
    });
  }
}
