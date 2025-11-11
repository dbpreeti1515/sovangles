import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/dropdown/app_drop_down.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

enum IdentityMethod { passport, driversLicense, residenceId }

class ResidenceController extends GetxController {
  // --------------------------- Controller ---------------------------
  final DropdownController countryController = DropdownController();
  final DropdownController stateController = DropdownController();

  // --------------------------- variables ---------------------------

  List<String> iconList = [
    AppSvgs.passport,
    AppSvgs.drivingLicense,
    AppSvgs.residenceId,
  ];

  List<String> nameList(BuildContext context) => [
    AppStrings.passport(context),
    AppStrings.driversLicense(context),
    AppStrings.residenceIdPermit(context),
  ];

  // List<String> nameList = [
  //   'Passport',
  //   'Driver’s license',
  //   'Residence ID / Residence Permit',
  // ];

  RxInt selectedIndex = (0).obs;

  Rx<IdentityMethod> selectedMethod = IdentityMethod.passport.obs;

  // --------------------------- methods ---------------------------
  void selectMethod(IdentityMethod method) {
    if (selectedMethod.value != method) {
      selectedMethod.value = method;
    }
  }
}
