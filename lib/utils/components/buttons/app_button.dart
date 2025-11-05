import 'package:flutter/material.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final double? fontSize;
  final double? height;
  final double? width;
  final double? borderRadius;
  final Color? borderColor;
  final double? elevation;
  final FontWeight? fontWeight;
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color,
    this.textColor,
    this.fontSize,
    this.height,
    this.width,
    this.borderRadius,
    this.borderColor,
    this.elevation,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return SizedBox(
      width: width ?? sizer.w(362),
      height: height ?? sizer.h(44),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: elevation ?? 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 0),
          ),
          side: BorderSide(color: borderColor ?? Colors.transparent),
        ),

        child: AppText(
          text: text,
          fontSize: fontSize ?? 16,
          fontWeight: fontWeight ?? FontWeight.w600,
          color: textColor ?? AppColors.black,
        ),
      ),
    );
  }
}

class ReusableButton extends StatelessWidget {
  final Function()? onTap;
  final double height;
  final double? width;
  final String text;
  final Color textColor;
  final double borderRadius;
  final TextStyle? textStyle;
  final bool isEnable;
  final Widget? iconImage;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? buttonColor;
  final Color? borderColor;
  const ReusableButton({
    super.key,
    required this.onTap,
    required this.height,
    this.width,
    required this.text,
    required this.textColor,
    this.borderRadius = 50.0,
    this.textStyle,
    this.isEnable = true,
    this.iconImage,
    this.fontSize,
    this.fontWeight,
    this.buttonColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return GestureDetector(
      onTap: isEnable ? onTap : null,
      child: Container(
        alignment: Alignment.center,
        height: height,
        width: width ?? sizer.w(362),
        decoration: BoxDecoration(
          color: isEnable ? buttonColor : AppColors.grey2,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: borderColor != null ? 1 : 0,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: sizer.w(10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              iconImage ?? SizedBox.shrink(),
              iconImage != null
                  ? SizedBox(width: sizer.w(10))
                  : SizedBox.shrink(),
              AppText(
                text: text,
                fontSize: fontSize ?? sizer.w(16),
                fontWeight: fontWeight ?? FontWeight.w600,
                color: textColor,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
