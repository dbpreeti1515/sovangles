import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sovangels/features/home_section/controllers/incident_sheet_controller.dart';
import 'package:sovangels/features/report_section/controller/reports_controller.dart';
import 'package:sovangels/features/report_section/views/widgets/incident_type_chip.dart';
import 'package:sovangels/features/report_section/views/widgets/photo_evidence_picker.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/helper/geocoding_helper.dart';
import 'package:sovangels/utils/validators/validators.dart';

class CreateIncidentReport {
  static void createIncidentReport(
    BuildContext context, {
    VoidCallback? onReportSubmitted,
    required LatLng position,
  }) {
    final sizer = AppSizer(context);
    final ReportsController reportsController = Get.put(ReportsController());
    final controller = Get.put(IncidentSheetController());

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) => SafeArea(
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: sizer.h(700)),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(sizer.w(20)),
                  topRight: Radius.circular(sizer.w(20)),
                ),
              ),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(sizer.w(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              AppText(
                                text: AppStrings.createReport(context),
                                fontSize: sizer.w(13),
                                fontWeight: FontWeight.w500,
                                color: AppColors.grey1,
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.pop();
                                },
                                child: Icon(
                                  CupertinoIcons.xmark_circle,
                                  size: sizer.w(24),
                                  color: AppColors.grey1,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: sizer.h(4)),
                          // Location title
                          FutureBuilder<AddressResult>(
                            future: getAddressFromLatLng(
                              latitude: position.latitude,
                              longitude: position.longitude,
                            ),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Text('Fetching location...');
                              }

                              final data = snapshot.data!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    text: data.address,
                                    fontSize: sizer.w(17),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                    maxLines: 2,
                                  ),
                                  if (data.subAddress.isNotEmpty)
                                    AppText(
                                      text: data.subAddress,
                                      fontSize: sizer.w(14),
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.greyText6,
                                      maxLines: 2,
                                    ),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: sizer.h(15)),
                          AppText(
                            text: AppStrings.description(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.shelterBlack,
                          ),
                          SizedBox(height: sizer.w(4)),
                          AppTextfield(
                            validator: (value) =>
                                Validator.nullValidator(value, context),
                            controller: reportsController.descriptionController,
                            maxLines: 3,
                            hintText:
                                AppStrings.provideDetailsAboutWhatHappened(
                                  context,
                                ),
                            hintFontSize: sizer.w(12),
                          ),
                          SizedBox(height: sizer.h(12)),
                          PhotoEvidencePicker(
                            sizer: sizer,
                            controller: reportsController,
                            selectedImages:
                                reportsController.selectedAreaImages,
                            // category: ReportCategory.createIncident,
                          ),
                          SizedBox(height: sizer.h(12)),
                          AppText(
                            text: AppStrings.incidentType(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: sizer.h(4)),
                          Obx(() {
                            final incidentTypeController =
                                reportsController.incidentTypeController;
                            if (incidentTypeController.isLoading.value) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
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
                                      controller: reportsController,
                                      sizer: sizer,
                                    ),
                                  )
                                  .toList(),
                            );
                          }),
                          SizedBox(height: sizer.h(10)),
                        ],
                      ),
                    ),
                    SizedBox(height: sizer.h(8)),
                    // button
                    Align(
                      alignment: Alignment.center,
                      child: AppButton(
                        text: AppStrings.post(context),
                        onPressed: () {
                          // Validate non-form fields first
                          if (reportsController.selectedIncidentTypes.isEmpty) {
                            Fluttertoast.showToast(
                              msg: AppStrings.pleaseSelectIncidentType(context),
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.BOTTOM,
                            );
                            controller.formKey.currentState!.validate();
                            return;
                          }
                          // Validate form fields (description has validator attached)
                          if (controller.formKey.currentState!.validate()) {
                            context.pop(); // Close the modal first`
                            onReportSubmitted?.call(); // Call the callback
                          }
                        },
                        color: AppColors.goldenAmber,
                        textColor: AppColors.white,
                        fontSize: sizer.w(16),
                        fontWeight: FontWeight.w600,
                        borderRadius: sizer.w(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      if (Get.isRegistered<ReportsController>()) {
        Get.find<ReportsController>().clearControllers();
        Get.delete<ReportsController>();
      }
    });
  }
}
