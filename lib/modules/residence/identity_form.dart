import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/core/constants/app_sizer.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_svgs.dart';
import '../../core/utils/app_text.dart';
import '../../core/utils/app_textfield.dart';

class PassportForm extends StatelessWidget {
  const PassportForm({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final height = MediaQuery.of(context).size.height;
    double h(double inputHeight) => height * (inputHeight / 1377);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.passportNum,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(hintText: AppStrings.eg),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.countryOfIssue,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(
          readOnly: true,
          hintText: AppStrings.selectCountry,
          suffixIcon: Icon(Icons.keyboard_arrow_down),
        ),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.expiryDate,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.uploadPassport,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(9)),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset(AppSvgs.uploads, width: appSizer.w(362)),
        ),
        SizedBox(height: h(250)),
      ],
    );
  }
}

class DrivingLicenseForm extends StatelessWidget {
  const DrivingLicenseForm({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final height = MediaQuery.of(context).size.height;
    double h(double inputHeight) => height * (inputHeight / 1377);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.licenseNum,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(hintText: AppStrings.eg),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.stateOfIssue,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(
          readOnly: true,
          hintText: AppStrings.selectState,
          suffixIcon: Icon(Icons.keyboard_arrow_down),
        ),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.expiryDate,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.uploadFront,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(9)),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset(AppSvgs.uploads, width: appSizer.w(362)),
        ),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.uploadFront,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(9)),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset(AppSvgs.uploads, width: appSizer.w(362)),
        ),
        SizedBox(height: h(250)),
      ],
    );
  }
}

class ResidencePermitForm extends StatelessWidget {
  const ResidencePermitForm({super.key});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    final height = MediaQuery.of(context).size.height;
    double h(double inputHeight) => height * (inputHeight / 1377);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.residenceNum,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(hintText: AppStrings.eg),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.countryOfIssue,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(
          readOnly: true,
          hintText: AppStrings.selectCountry,
          suffixIcon: Icon(Icons.keyboard_arrow_down),
        ),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.expiryDate,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(5)),
        AppTextfield(),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.uploadFront,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(9)),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset(AppSvgs.uploads, width: appSizer.w(362)),
        ),
        SizedBox(height: h(10)),
        AppText(
          text: AppStrings.uploadFront,
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: h(9)),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset(AppSvgs.uploads, width: appSizer.w(362)),
        ),
        SizedBox(height: h(250)),
      ],
    );
  }
}
