import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class AppTextfield extends StatelessWidget {
  const AppTextfield({
    super.key,
    this.hintText = '',
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.readOnly = false,
    this.height,
    this.maxLines = 1,
    this.validator,
    this.borderColor,
    this.hintFontSize,
    this.fillColor = AppColors.white,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final String hintText;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool readOnly;
  final double? height;
  final int? maxLines;
  final FormFieldValidator<String>? validator;
  final Color? borderColor;
  final double? hintFontSize;
  final Color fillColor;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;


  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final sizer = AppSizer(context);

    return SizedBox(
      height: height,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        readOnly: readOnly,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        textCapitalization: textCapitalization,

        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) {
          FocusScope.of(context).unfocus(); // hides keyboard
        },

        style: TextStyle(
          fontFamily: GoogleFonts.montserrat().fontFamily,
          fontSize: w * 0.0348,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),

        decoration: InputDecoration(
          filled: true,
          fillColor: fillColor,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: GoogleFonts.montserrat().fontFamily,
            fontWeight: FontWeight.w500,
            fontSize: hintFontSize ?? sizer.w(14),
            color: AppColors.shelterGrey,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.greyBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.white2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.red),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.greyBorder),
          ),
        ),
      ),
    );
  }
}
