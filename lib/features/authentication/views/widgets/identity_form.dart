import 'package:flutter/material.dart';
import 'package:sovangels/features/authentication/controllers/residence_controller.dart';
import 'package:sovangels/utils/components/containers/doc_upload_container.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';
import 'package:sovangels/utils/constants/app_list.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/components/text/app_text.dart';
import '../../../../utils/components/textfields/app_textfield.dart';

class PassportForm extends StatelessWidget {
  final ResidenceController residenceController;
  const PassportForm({super.key, required this.residenceController});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.passportNum(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(hintText: AppStrings.eg(context)),

        SizedBox(height: appSizer.h(10)),

        CustomExpandedDropdown(
          title: AppStrings.countryOfIssue(context),
          hintText: AppStrings.selectCountry(context),
          controller: residenceController.countryController,
          listOfItems: AppList.countryList,
        ),

        SizedBox(height: appSizer.h(10)),
        AppText(
          text: AppStrings.expiryDate(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(),
        SizedBox(height: appSizer.h(10)),
        DocUploadContainer(
          title: AppStrings.uploadPassport(context),
          sizer: appSizer,
        ),
      ],
    );
  }
}

class DrivingLicenseForm extends StatelessWidget {
  final ResidenceController residenceController;
  const DrivingLicenseForm({super.key, required this.residenceController});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.licenseNum(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(hintText: AppStrings.eg(context)),
        SizedBox(height: appSizer.h(10)),
        CustomExpandedDropdown(
          title: AppStrings.stateOfIssue(context),
          hintText: AppStrings.selectState(context),
          controller: residenceController.stateController,
          listOfItems: AppList.stateList,
        ),

        SizedBox(height: appSizer.h(10)),
        AppText(
          text: AppStrings.expiryDate(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(),
        SizedBox(height: appSizer.h(10)),

        DocUploadContainer(
          title: AppStrings.uploadFront(context),
          sizer: appSizer,
        ),

        SizedBox(height: appSizer.h(16)),
        DocUploadContainer(
          title: AppStrings.uploadBack(context),
          sizer: appSizer,
        ),
      ],
    );
  }
}

class ResidencePermitForm extends StatelessWidget {
  final ResidenceController residenceController;
  const ResidencePermitForm({super.key, required this.residenceController});

  @override
  Widget build(BuildContext context) {
    final appSizer = AppSizer(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: AppStrings.residenceNum(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(hintText: AppStrings.eg(context)),
        SizedBox(height: appSizer.h(10)),
        CustomExpandedDropdown(
          title: AppStrings.countryOfIssue(context),
          hintText: AppStrings.selectCountry(context),
          controller: residenceController.countryController,
          listOfItems: AppList.countryList,
        ),
        SizedBox(height: appSizer.h(10)),
        AppText(
          text: AppStrings.expiryDate(context),
          fontSize: appSizer.w(13),
          fontWeight: FontWeight.w600,
          color: AppColors.shelterBlack,
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(),
        SizedBox(height: appSizer.h(10)),

        DocUploadContainer(
          title: AppStrings.uploadFront(context),
          sizer: appSizer,
        ),

        SizedBox(height: appSizer.h(16)),

        DocUploadContainer(
          title: AppStrings.uploadBack(context),
          sizer: appSizer,
        ),
      ],
    );
  }
}
