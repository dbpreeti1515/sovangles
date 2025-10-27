import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_svgs.dart';

class ResidenceController extends GetxController {
  List<String> iconList = [
    AppSvgs.passport,
    AppSvgs.drivingLicense,
    AppSvgs.residenceId,
  ];
  
  List<String> nameList = [
    'Passport',
    'Driver’s license',
    'Residence ID / Residence Permit',
  ];

  RxInt selectedIndex = (-1).obs;
}
