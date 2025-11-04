import 'package:get/get.dart';

class SosController extends GetxController {
  // Observable variable for SOS button state
  final RxBool _isSosActive = false.obs;
  final isSnackBarActive = false.obs;

  // Observable variable for emergency count
  final RxInt _emergencyCount = 0.obs;
  final RxInt _nearbyUsersCount = 12.obs;
  final RxInt _emergencyContactsCount = 3.obs;
  final RxInt _emergencyTime = 30.obs;

  bool get isSosActive => _isSosActive.value;
  int get emergencyCount => _emergencyCount.value;
  int get nearbyUsersCount => _nearbyUsersCount.value;
  int get emergencyContactsCount => _emergencyContactsCount.value;
  int get emergencyTime => _emergencyTime.value;
}
