import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/constants/app_sizer.dart';
import 'package:sovangels/core/constants/app_strings.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';
import 'package:sovangels/modules/tab_bar_controller/reports/controllers/reports_controller.dart';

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
        Obx(() {
          final imagePath = controller.selectedImagePath.value;
          return GestureDetector(
            onTap: () {
              // TODO: Implement image picker
            },
            child: SvgPicture.asset(AppSvgs.addPhotoIcon, width: sizer.w(348)),
          );
        }),
      ],
    );
  }
}

class _RoundedDashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashWidth;
  final double dashGap;

  _RoundedDashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashWidth,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()..addRRect(rect);
    final pathMetrics = path.computeMetrics();

    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        final extractPath = metric.extractPath(distance, next);
        canvas.drawPath(extractPath, paint);
        distance = next + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
