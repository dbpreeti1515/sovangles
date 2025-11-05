import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class AddressOptionCard extends StatelessWidget {
  final String? image;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const AddressOptionCard({
    super.key,
    this.image,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    AppSizer sizer = AppSizer(context);
    final mq = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: mq.height * 0.012),
        padding: EdgeInsets.all(mq.width * 0.04),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(sizer.w(12)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha((.05 * 255).round()),
              blurRadius: sizer.w(6),
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Circular Icon background
            Container(
              width: sizer.w(35),
              height: sizer.h(35),
              decoration: BoxDecoration(
                color: AppColors.greyBorder,
                shape: BoxShape.circle,
              ),
              padding: EdgeInsets.all(sizer.h(6)),
              child: SvgPicture.asset(
                image ?? '',
                width: sizer.w(20),
                height: sizer.h(17),
                fit: BoxFit.scaleDown,
              ),
            ),
            SizedBox(width: sizer.w(16)),
            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: title,
                    fontSize: sizer.w(16),
                    fontWeight: FontWeight.w500,
                    color: AppColors.black1,
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    SizedBox(height: mq.height * 0.004),
                    AppText(
                      text: subtitle!,
                      fontSize: sizer.w(12),
                      fontWeight: FontWeight.w500,
                      color: AppColors.blackText,
                      maxLines: 1,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
