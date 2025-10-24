import 'package:flutter/material.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/core/utils/app_text.dart';

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.onTap, required this.text});

  final VoidCallback? onTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: w * 0.1,
        width: w,
        decoration: BoxDecoration(
          color: AppColors.goldenAmber,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: AppText(
            text: text,
            fontWeight: FontWeight.w600,
            fontSize: w * 0.0398,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
