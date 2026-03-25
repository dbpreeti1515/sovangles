import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/views/widgets/incident_type_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/location_selector.dart';
import 'package:sovangels/features/report_section/views/widgets/metro_location_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/photo_evidence_picker.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/utils/validators/validators.dart';

class MetroStationIncidentForm extends StatelessWidget {
  final ReportsController controller;
  final AppSizer sizer;
  final String status;
  const MetroStationIncidentForm({
    super.key,
    required this.controller,
    required this.sizer,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    return Padding(
      padding: EdgeInsets.all(sizer.w(8)),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: sizer.w(20)),
                SizedBox(width: sizer.w(8)),
                AppText(
                  text: AppStrings.metroStationIncident(context),
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w500,
                  color: AppColors.shelterBlack,
                ),
              ],
            ),
            SizedBox(height: sizer.w(13)),
            LocationSelector(
              controller: controller,
              sizer: sizer,
              isMetroMode: true,
            ),
            SizedBox(height: sizer.w(13)),
            AppText(
              text: AppStrings.incidentArea(context),
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: sizer.h(4)),
            Wrap(
              spacing: sizer.w(12),
              runSpacing: sizer.h(12),
              children: [
                MetroLocationChip(
                  label: AppStrings.platform(context),
                  controller: controller,
                  sizer: sizer,
                ),
                MetroLocationChip(
                  label: AppStrings.entranceExit(context),
                  controller: controller,
                  sizer: sizer,
                ),
                MetroLocationChip(
                  label: AppStrings.insideTheTrain(context),
                  controller: controller,
                  sizer: sizer,
                ),
                MetroLocationChip(
                  label: AppStrings.stairs(context),
                  controller: controller,
                  sizer: sizer,
                ),
              ],
            ),
            SizedBox(height: sizer.h(13)),
            AppText(
              text: AppStrings.incidentType(context),
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: sizer.h(4)),
            Obx(() {
              final incidentTypeController = controller.incidentTypeController;
              if (incidentTypeController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (incidentTypeController.incidentTypes.isEmpty) {
                return AppText(
                  text: 'No incident types available',
                  fontSize: sizer.w(12),
                  color: AppColors.greyText,
                );
              }
              return Wrap(
                spacing: sizer.w(4),
                runSpacing: sizer.w(4),
                children: incidentTypeController.incidentTypes
                    .map(
                      (incidentType) => IncidentTypeChip.fromData(
                        data: incidentType,
                        controller: controller,
                        sizer: sizer,
                      ),
                    )
                    .toList(),
              );
            }),
            SizedBox(height: sizer.h(20)),
            AppText(
              text: AppStrings.description(context),
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w500,
              color: AppColors.shelterBlack,
            ),
            SizedBox(height: sizer.w(4)),
            AppTextfield(
              validator: (value) => Validator.nullValidator(value, context),
              controller: controller.descriptionController,
              maxLines: 3,
              hintText: AppStrings.provideDetailsAboutWhatHappened(context),
              hintFontSize: sizer.w(12),
            ),
            SizedBox(height: sizer.h(13)),
            PhotoEvidencePicker(
              sizer: sizer,
              controller: controller,
              selectedImages: controller.selectedAreaImages,
              // category: ReportCategory.metro,
            ),
            SizedBox(height: sizer.w(16)),
            AppButton(
              text: AppStrings.post(context),
              onPressed: () {
                // Validate non-form fields first
                if (controller.location.value.isEmpty) {
                  Fluttertoast.showToast(
                    msg: AppStrings.pleaseSelectLocation(context),
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                  );
                  formKey.currentState!.validate();
                  return;
                }
                if (controller.selectedMetroLocations.isEmpty) {
                  Fluttertoast.showToast(
                    msg: AppStrings.pleaseSelectIncidentArea(context),
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                  );
                  formKey.currentState!.validate();
                  return;
                }
                if (controller.selectedIncidentTypes.isEmpty) {
                  Fluttertoast.showToast(
                    msg: AppStrings.pleaseSelectIncidentType(context),
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                  );
                  formKey.currentState!.validate();
                  return;
                }
                // Validate form fields (description has validator attached)
                if (formKey.currentState!.validate()) {
                  status == 'approved'
                      ? controller.createMetroIncidentReport(context: context)
                      : context.push(
                          AppConstants.verifyIdScreen,
                          extra: "Profile_Flow",
                        );
                }
              },
              color: AppColors.goldenAmber,
              textColor: AppColors.white,
              fontSize: sizer.w(16),
              fontWeight: FontWeight.w600,
              height: sizer.h(42),
              borderRadius: sizer.w(12),
            ),
          ],
        ),
      ),
    );
  }
}
