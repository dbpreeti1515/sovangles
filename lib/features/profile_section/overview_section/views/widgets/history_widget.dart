import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/profile_section/overview_section/controllers/my_report_controller.dart';
import 'package:sovangels/features/profile_section/overview_section/models/my_history_model.dart';
import 'package:sovangels/features/profile_section/setting_section/views/widgets/custom_alert_popup.dart';
import 'package:sovangels/utils/components/buttons/app_button.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/helper/geocoding_helper.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReportCard extends StatelessWidget {
  final ReportData report;

  const ReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    final relativeTime = _formatRelativeTime(report.createdAt);
    final controller = Get.find<MyReportController>();
    return Container(
      padding: EdgeInsets.all(sizer.w(16)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizer.w(12)),
        border: Border.all(color: AppColors.greyBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FutureBuilder<AddressResult>(
                future:
                    report.location?.coordinates != null &&
                        report.location?.coordinates?.isNotEmpty == true
                    ? getAddressFromLatLng(
                        latitude: report.location?.coordinates?[1] ?? 0.0,
                        longitude: report.location?.coordinates?[0] ?? 0.0,
                      )
                    : Future.value(
                        AddressResult(
                          address: AppStrings.unknown(context),
                          subAddress: '',
                        ),
                      ),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Text(AppStrings.fetchingLocation(context));
                  }
                  final data = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: sizer.w(320),
                        child: AppText(
                          text: data.address,
                          fontSize: sizer.w(17),
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                          maxLines: 2,
                        ),
                      ),
                      if (data.subAddress.isNotEmpty)
                        SizedBox(
                          width: sizer.w(320),
                          child: AppText(
                            text: data.subAddress,
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w400,
                            color: AppColors.greyText6,
                            maxLines: 2,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
          SizedBox(height: sizer.h(12)),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: sizer.w(10),
                  vertical: sizer.h(2),
                ),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(sizer.w(4)),
                ),
                child: AppText(
                  text: report.category?.capitalizeFirst ?? '',
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              SizedBox(width: sizer.w(12)),
              report.category == 'metro'
                  ? AppText(
                      text: report.incidentArea ?? '',
                      fontSize: sizer.w(14),
                      fontWeight: FontWeight.w400,
                      color: AppColors.black,
                    )
                  : SizedBox.shrink(),
            ],
          ),
          SizedBox(height: sizer.h(12)),

          // Incident Tags (Styled capsules)
          if (report.incidentType != null &&
              report.incidentType!.isNotEmpty) ...[
            SizedBox(
              height: sizer.h(30),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: report.incidentType!.length,
                separatorBuilder: (context, index) =>
                    SizedBox(width: sizer.w(8)),
                itemBuilder: (context, index) {
                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sizer.w(12),
                      vertical: sizer.h(6),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightRed,
                      borderRadius: BorderRadius.circular(sizer.w(14)),
                    ),
                    child: Center(
                      child: AppText(
                        text: report.incidentType![index].name ?? '',
                        fontSize: sizer.w(12),
                        fontWeight: FontWeight.w600,
                        color: AppColors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: sizer.h(8)),
          ],

          // Content Box (Grey Container)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(sizer.w(12)),
            decoration: BoxDecoration(
              color: AppColors.greyContainer,
              borderRadius: BorderRadius.circular(sizer.w(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: report.description ?? '',
                  fontSize: sizer.w(14),
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                  maxLines: 10,
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: AppText(
                    text: relativeTime,
                    fontSize: sizer.w(11),
                    fontWeight: FontWeight.w400,
                    color: AppColors.grey1,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: sizer.h(12)),
          Row(
            children: [
              Container(
                width: sizer.w(35),
                height: sizer.w(35),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(sizer.w(10)),
                ),
                child: Icon(
                  Icons.thumb_up_outlined,
                  size: sizer.w(16),
                  color: AppColors.green,
                ),
              ),
              SizedBox(width: sizer.w(4)),
              AppText(
                text: report.likes.toString(),
                color: AppColors.green,
                fontSize: sizer.w(20),
                fontWeight: FontWeight.w600,
              ),
              SizedBox(width: sizer.w(8)),
              Container(
                width: sizer.w(35),
                height: sizer.w(35),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(sizer.w(10)),
                ),
                child: Icon(
                  Icons.thumb_down_outlined,
                  size: sizer.w(16),
                  color: AppColors.red,
                ),
              ),
              SizedBox(width: sizer.w(4)),
              AppText(
                text: report.dislikes.toString(),
                color: AppColors.red,
                fontSize: sizer.w(20),
                fontWeight: FontWeight.w600,
              ),
              Spacer(),
              SafeArea(
                child: ReusableButton(
                  onTap: () {
                    CustomAlertPopup.showCustomAlertPopup(
                      context: context,
                      icon: Icons.delete,
                      title: AppStrings.deleteReport(context),
                      description: AppStrings.deleteReportDesc(context),
                      onTapText: AppStrings.yes(context),
                      onTap: () {
                        controller.deleteReport(
                          context: context,
                          id: report.id ?? "",
                        );
                      },
                    );
                  },
                  text: AppStrings.delete(context),
                  fontSize: sizer.w(14),
                  textColor: AppColors.red,
                  buttonColor: AppColors.red.withValues(alpha: 0.1),
                  borderColor: AppColors.red,
                  borderRadius: sizer.w(8),
                  iconImage: SvgPicture.asset(
                    AppSvgs.deleteIcon,
                    colorFilter: ColorFilter.mode(
                      AppColors.red,
                      BlendMode.srcIn,
                    ),
                    height: sizer.w(16),
                    width: sizer.w(16),
                  ),
                  width: sizer.w(100),
                  height: sizer.h(35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatRelativeTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dateTime = DateTime.parse(dateStr).toLocal();
      return timeago.format(dateTime);
    } catch (e) {
      return dateStr.length >= 10 ? dateStr.substring(0, 10) : dateStr;
    }
  }
}
