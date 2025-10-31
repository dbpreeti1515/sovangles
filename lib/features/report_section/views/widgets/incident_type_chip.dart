import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';

class IncidentTypeChip extends StatelessWidget {
  final String label;
  final String iconText;
  final ReportsController controller;
  final AppSizer sizer;

  const IncidentTypeChip({
    super.key,
    required this.label,
    required this.iconText,
    required this.controller,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.isIncidentTypeSelected(label);
      return GestureDetector(
        onTap: () => controller.toggleIncidentType(label),
        child: Container(
          height: sizer.w(34),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.goldenAmber2 : AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(8)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sizer.w(15)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(iconText, style: TextStyle(fontSize: sizer.w(20))),
                SizedBox(width: sizer.w(6)),
                AppText(
                  text: label,
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.white : AppColors.primary,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
