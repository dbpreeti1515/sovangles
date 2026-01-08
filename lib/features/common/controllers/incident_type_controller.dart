import 'dart:developer';

import 'package:get/get.dart';
import 'package:sovangels/features/common/common_repo/repository.dart';
import 'package:sovangels/features/common/models/incident_type_model.dart';

class IncidentTypeController extends GetxController {
  // ******************* Rx Variables *******************
  final RxList<IncidentTypesData> incidentTypes = <IncidentTypesData>[].obs;
  final RxBool isLoading = false.obs;

  // ******************* Dependency Injection *******************
  final CommonRepo commonRepo;

  IncidentTypeController({CommonRepo? repo})
    : commonRepo = repo ?? CommonRepo();

  // ******************* Api Methods *******************
  Future<void> getIncidentTypes() async {
    try {
      isLoading.value = true;
      final response = await commonRepo.getIncidentTypes();
      final model = IncidentTypeModel.fromJson(response);
      if (model.status == true) {
        incidentTypes.value = model.data ?? [];
      }
    } catch (e) {
      log("Error fetching incident types: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    getIncidentTypes();
    super.onInit();
  }
}
