import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppText extends StatelessWidget {
  const AppText({
    super.key,
    required this.text,
    this.fontSize,
    this.color,
    this.fontWeight,
    this.height,
    this.maxLines,
    this.textAlign,
    this.textDecoration,
    this.fontStyle = FontStyle.normal,
  });

  final String text;
  final double? fontSize;
  final Color? color;
  final FontWeight? fontWeight;
  final double? height;
  final int? maxLines;
  final TextAlign? textAlign;
  final TextDecoration? textDecoration;
  final FontStyle? fontStyle;

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final width = MediaQuery.sizeOf(context).width;
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: fontSize ?? width * 0.065,
        fontWeight: fontWeight ?? FontWeight.w700,
        fontStyle: fontStyle,
        color: color ?? Colors.black,
        height: height ?? (h > 650 ? h / 600 : h / 600),
        decoration: textDecoration ?? TextDecoration.none,
      ),
      textAlign: textAlign ?? TextAlign.start,
      maxLines: maxLines ?? 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
