import 'package:get/get.dart';

class NotificationController extends GetxController {
  final RxBool _nearbyIncidents = true.obs;
  final RxBool _trustScoreChanges = false.obs;

  bool get nearbyIncidents => _nearbyIncidents.value;
  bool get trustScoreChanges => _trustScoreChanges.value;

  // Expose the observables for direct access in UI
  RxBool get nearbyIncidentsObs => _nearbyIncidents;
  RxBool get trustScoreChangesObs => _trustScoreChanges;

  void toggleNearbyIncidents(bool value) {
    _nearbyIncidents.value = value;
  }

  void toggleTrustScoreChanges(bool value) {
    _trustScoreChanges.value = value;
  }
}
