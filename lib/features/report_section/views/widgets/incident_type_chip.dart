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
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(12),
            vertical: sizer.w(6),
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.goldenAmber2 : AppColors.grey2,
            borderRadius: BorderRadius.circular(sizer.w(8)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                iconText,
                style: TextStyle(fontSize: sizer.w(18)),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: sizer.w(6)),
              Flexible(
                child: AppText(
                  text: label,
                  fontSize: sizer.w(13),
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.white : AppColors.primary,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
