import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/core/constants/app_colors.dart';

class AppTextfield extends StatelessWidget {
  const AppTextfield({
    super.key,
    this.hintText = '',
    this.obscureText = false,
    this.prefixIcon,
  });

  final String hintText;
  final bool obscureText;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return TextFormField(
      obscureText: obscureText,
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
            ? const Icon(Icons.remove_red_eye_outlined, color: Colors.grey)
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
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: AppColors.white2),
        ),
      ),
    );
  }
}
