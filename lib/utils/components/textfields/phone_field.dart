import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class PhoneInputField extends StatelessWidget {
  final PhoneController controller;
  final String? hintText;
  final String? Function(PhoneNumber?)? validator;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.hintText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return PhoneFormField(
      controller: controller,
      validator:
          validator ??
          PhoneValidator.compose([
            PhoneValidator.required(
              context,
              errorText: AppStrings.pleaseEnterValidPhoneNumber(context),
            ),
            PhoneValidator.validMobile(
              context,
              errorText: AppStrings.pleaseEnterValidPhoneNumber(context),
            ),
          ]),
      countrySelectorNavigator: CountrySelectorNavigator.draggableBottomSheet(
        backgroundColor: AppColors.white1,
        titleStyle: GoogleFonts.montserrat(
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
        subtitleStyle: GoogleFonts.montserrat(
          fontSize: sizer.w(14),
          fontWeight: FontWeight.w600,
          color: AppColors.grey1,
        ),
        searchBoxDecoration: InputDecoration(
          filled: true,
          fillColor: AppColors.white,
          prefixIcon: Padding(
            padding: EdgeInsets.all(sizer.w(13)),
            child: SvgPicture.asset(AppSvgs.searchIcon),
          ),
          hintText: AppStrings.search(context),
          hintStyle: TextStyle(
            fontFamily: GoogleFonts.montserrat().fontFamily,
            fontWeight: FontWeight.w500,
            fontSize: sizer.w(20),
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
      countryButtonStyle: CountryButtonStyle(
        flagSize: sizer.w(22),
        padding: EdgeInsets.only(left: sizer.w(20)),
      ),
      style: GoogleFonts.montserrat(
        fontSize: sizer.w(14),
        fontWeight: FontWeight.w600,
        color: AppColors.black,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        hintText: hintText ?? AppStrings.enterPhoneNum(context),
        hintStyle: GoogleFonts.montserrat(
          fontWeight: FontWeight.w400,
          fontSize: sizer.w(14),
          color: AppColors.shelterGrey,
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: sizer.h(14),
          horizontal: sizer.w(16),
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
    );
  }
}
