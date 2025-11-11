import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class CommonContainer extends StatelessWidget {
  const CommonContainer({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.value,
    required this.containerColor,
    required this.userContainerColor,
    this.userContainerTextColor,
    this.imageColor,
  });

  final String imageUrl;
  final String title;
  final String value;
  final Color containerColor;
  final Color userContainerColor;
  final Color? imageColor;
  final Color? userContainerTextColor;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    final Color? iconColor = imageColor; // Local variable for null promotion

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: mq.width * 0.035,
        vertical: mq.height * 0.02,
      ),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                imageUrl,
                height: mq.height * 0.02,
                fit: BoxFit.scaleDown,
                colorFilter: iconColor != null
                    ? ColorFilter.mode(iconColor, BlendMode.srcIn)
                    : null,
              ),
              SizedBox(width: mq.width * 0.02),
              SizedBox(
                width: mq.width * 0.42,
                child: AppText(
                  text: title,
                  fontSize: mq.width * 0.032,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black1,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.03,
              vertical: mq.height * 0.005,
            ),
            decoration: BoxDecoration(
              color: userContainerColor,
              borderRadius: BorderRadius.circular(mq.width * 0.015),
            ),
            child: AppText(
              text: value,
              fontSize: mq.width * 0.032,
              fontWeight: FontWeight.w400,
              color: userContainerTextColor ?? AppColors.black1,
            ),
          ),
        ],
      ),
    );
  }
}
