import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/features/profile_section/setting_section/models/get_emargency_contact_model.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class ContactCard extends StatelessWidget {
  final GetEmergencyContactData contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final AppSizer sizer;

  const ContactCard({
    super.key,
    required this.contact,
    required this.onEdit,
    required this.onDelete,
    required this.sizer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: sizer.h(12),
        horizontal: sizer.w(20),
      ),
      margin: EdgeInsets.only(bottom: sizer.h(12)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizer.w(10)),
        border: Border.all(color: AppColors.white2, width: sizer.w(1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            text: contact.name ?? '',
            fontSize: sizer.w(16),
            fontWeight: FontWeight.w600,
            color: AppColors.shelterBlack,
            maxLines: 1,
          ),
          SizedBox(height: sizer.w(4)),
          AppText(
            text: contact.phoneNo ?? '',
            fontSize: sizer.w(14),
            fontWeight: FontWeight.w500,
            color: AppColors.greyText,
            maxLines: 1,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                text: contact.relationship ?? '',
                fontSize: sizer.w(14),
                fontWeight: FontWeight.w500,
                color: AppColors.greyText,
                maxLines: 1,
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: onEdit,
                    child: SvgPicture.asset(
                      AppSvgs.editIcon,
                      height: sizer.h(25),
                      width: sizer.w(25),
                    ),
                  ),
                  SizedBox(width: sizer.w(15)),
                  GestureDetector(
                    onTap: onDelete,
                    child: SvgPicture.asset(
                      AppSvgs.deleteIcon,
                      height: sizer.h(25),
                      width: sizer.w(25),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
