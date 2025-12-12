import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/emergancy_contact_controller.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/add_emergency_contact_dialogue.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/emegency_contact.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/bottom_sheet/app_bottom_sheet.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class EmergencyContactScreen extends StatelessWidget {
  EmergencyContactScreen({super.key});

  final EmerancyContactController controller = Get.put(
    EmerancyContactController(),
  );

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: SimpleAppBar(
        title: AppStrings.emergencyContacts(context),
        leadingTap: () => context.pop(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(sizer.w(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Info Text ---
              AppText(
                text: AppStrings.emergencyContact(context),
                fontSize: sizer.w(16),
                fontWeight: FontWeight.w700,
                color: AppColors.shelterBlack,
              ),
              SizedBox(height: sizer.h(5)),
              AppText(
                text: AppStrings.emergencyContactDescription(context),
                fontSize: sizer.w(16),
                fontWeight: FontWeight.w400,
                color: AppColors.greyText2,
                maxLines: 2,
              ),
              SizedBox(height: sizer.h(20)),
              // --- How it Works Container ---
              Container(
                alignment: Alignment.centerLeft,
                width: double.infinity,
                padding: EdgeInsets.all(sizer.w(20)),
                decoration: BoxDecoration(
                  color: AppColors.blueContainer,
                  borderRadius: BorderRadius.circular(sizer.w(10)),
                  border: Border.all(
                    width: sizer.w(1.5),
                    color: AppColors.blueBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          AppSvgs.shieldIcon,
                          width: sizer.w(20),
                          height: sizer.h(20),
                          colorFilter: const ColorFilter.mode(
                            AppColors.blueText1,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: sizer.w(10)),
                        Expanded(
                          child: AppText(
                            text: AppStrings.howEmergencyContactsWork(context),
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w600,
                            color: AppColors.blueText,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: sizer.h(10)),
                    AppText(
                      text: AppStrings.instantlyNotified(context),
                      fontSize: sizer.w(12),
                      fontWeight: FontWeight.w400,
                      color: AppColors.blueText4,
                      maxLines: 2,
                    ),
                    AppText(
                      text: AppStrings.receiveYourRealTimeLocation(context),
                      fontSize: sizer.w(12),
                      fontWeight: FontWeight.w400,
                      color: AppColors.blueText4,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              SizedBox(height: sizer.h(20)),
              // --- Contact List/Empty State ---
              Obx(() {
                if (controller.isLoadingContacts.value) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: sizer.h(40)),
                      child: const CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }
                if (controller.contacts.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(width: double.infinity),
                      SvgPicture.asset(
                        AppSvgs.infoIcon,
                        width: sizer.w(30),
                        height: sizer.h(30),
                      ),
                      SizedBox(height: sizer.h(10)),
                      AppText(
                        text: AppStrings.noEmergencyContactsAdded(context),
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w400,
                        color: AppColors.greyText2,
                        maxLines: 1,
                      ),
                      AppText(
                        text: AppStrings.addUpTo3TrustedContactsForEmergencies(
                          context,
                        ),
                        fontSize: sizer.w(14),
                        fontWeight: FontWeight.w400,
                        color: AppColors.greyText2,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: sizer.h(20)),
                    ],
                  );
                } else {
                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.contacts.length,
                    itemBuilder: (context, index) {
                      final contact = controller.contacts[index];
                      return ContactCard(
                        contact: contact,
                        sizer: sizer,
                        onEdit: () {
                          showAddEmergencyContactDialogue(
                            context,
                            controller: controller,
                            contactToEdit: contact,
                            index: index,
                          );
                        },
                        onDelete: () {
                          AppBottomSheet.showCustomBottomSheet(
                            context,
                            submitTap: () {
                              controller.deleteEmergencyContact(
                                contact.sId ?? '',
                              );
                              context.pop();
                            },
                            message:
                                AppStrings.areYouSureYouWantToRemoveThisContact(
                                  context,
                                ),
                          );
                        },
                      );
                    },
                  );
                }
              }),

              Obx(
                () => Align(
                  alignment: Alignment.center,
                  child: ReusableButton(
                    isEnable: controller.canAddContact,
                    buttonColor: AppColors.black,
                    text: controller.canAddContact
                        ? AppStrings.addContacts(context)
                        : AppStrings.addContactsMaximumReach(context),
                    onTap: () {
                      showAddEmergencyContactDialogue(
                        context,
                        controller: controller,
                        contactToEdit: null,
                        index: null,
                      );
                    },
                    height: sizer.h(44),
                    width:
                        controller.canAddContact && controller.contacts.isEmpty
                        ? sizer.w(250)
                        : sizer.w(362),
                    textColor: controller.canAddContact
                        ? AppColors.white
                        : AppColors.greyText5,
                    borderRadius: sizer.w(10),
                    iconImage: SvgPicture.asset(
                      AppSvgs.userAddIcon,
                      width: sizer.w(20),
                      height: sizer.h(20),
                      colorFilter: ColorFilter.mode(
                        controller.canAddContact
                            ? AppColors.white
                            : AppColors.greyText5,

                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Save Changes Button
      bottomNavigationBar: SafeArea(
        child: Container(
          height: sizer.h(98),
          width: sizer.w(402),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((.2 * 255).round()),
                blurRadius: 5,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: sizer.w(22),
            vertical: sizer.h(22),
          ),
          child: AppButton(
            text: AppStrings.saveChanges(context),
            onPressed: () {
              context.pop();
            },
            height: sizer.h(44),
            width: sizer.w(358),
            textColor: AppColors.white,
            borderRadius: sizer.w(10),
            color: AppColors.goldenAmber,
          ),
        ),
      ),
    );
  }
}
