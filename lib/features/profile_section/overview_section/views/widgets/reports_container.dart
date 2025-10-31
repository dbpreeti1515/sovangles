import 'package:flutter/material.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class ReportsContainer extends StatelessWidget {
  const ReportsContainer({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.description,
    this.iconColor,
  });
  final IconData icon;
  final String title;
  final String value;
  final String description;
  final Color? iconColor;
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    return Container(
      alignment: Alignment.center,
      height: mq.height * 0.14,
      width: mq.width * 0.45,
      padding: EdgeInsets.symmetric(
        horizontal: mq.width * 0.02,
        vertical: mq.height * 0.02,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.grey2,
          width: mq.width * 0.005,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha((.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: mq.width * 0.02),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: iconColor ?? AppColors.green,
                  size: mq.width * 0.045,
                ),
                SizedBox(width: mq.width * 0.02),
                AppText(
                  text: title,
                  fontSize: mq.width * 0.033,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
              ],
            ),
            SizedBox(height: mq.height * 0.005),
            AppText(
              text: value,
              fontSize: mq.width * 0.055,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
            SizedBox(height: mq.height * 0.0025),
            AppText(
              text: description,
              fontSize: mq.width * 0.033,
              fontWeight: FontWeight.w400,
              color: AppColors.greyText,
            ),
          ],
        ),
      ),
    );
  }
}
