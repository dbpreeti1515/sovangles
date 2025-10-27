import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/core/constants/app_colors.dart';

class AppTextfield extends StatelessWidget {
  const AppTextfield({
    super.key,
    this.hintText = '',
    this.obscureText = false,
    this.prefixIcon,
    this.controller,
    this.keyboardType,
    this.onToggleVisibility,
    this.isPasswordHidden,
  });

  final String hintText;
  final bool obscureText;
  final Widget? prefixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  final RxBool? isPasswordHidden;
  final VoidCallback? onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText && (isPasswordHidden?.value ?? true),
      style: TextStyle(
        fontFamily: GoogleFonts.montserrat().fontFamily,
        fontSize: w * 0.0348,
        fontWeight: FontWeight.w600,
        color: AppColors.black,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: prefixIcon,
        suffixIcon: obscureText
            ? Obx(() => GestureDetector(
          onTap: onToggleVisibility,
          child: Icon(
            (isPasswordHidden?.value ?? true)
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.grey1,
          ),
        ),
        )
            : null,

        hintText: hintText,
        hintStyle: TextStyle(
          fontFamily: GoogleFonts.montserrat().fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: w * 0.0348,
          color: AppColors.shelterGrey,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.white2),
        ),
      ),
    );
  }
}
