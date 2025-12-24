import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/utils/components/image/cache_image.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';
import 'package:sovangels/utils/helper/date_formater.dart';
import 'package:sovangels/utils/helper/geocoding_helper.dart';

void showReportDetailsBottomSheet(
  BuildContext context,
  ReportDetailData report,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      final sizer = AppSizer(context);

      return Container(
        constraints: BoxConstraints(maxHeight: sizer.h(450)),
        decoration: BoxDecoration(
          color: AppColors.white1,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(sizer.w(16)),
          ),
        ),
        padding: EdgeInsets.all(sizer.w(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Center(
              child: Container(
                width: sizer.w(40),
                height: 4,
                margin: EdgeInsets.only(bottom: sizer.h(12)),
                decoration: BoxDecoration(
                  color: AppColors.grey2,
                  borderRadius: BorderRadius.circular(sizer.w(8)),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () {
                  context.pop();
                },
                child: Icon(
                  CupertinoIcons.xmark_circle,
                  size: sizer.w(28),
                  color: AppColors.grey1,
                ),
              ),
            ),
            SizedBox(height: sizer.h(12)),

            /// CONTENT
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<AddressResult>(
                      future: getAddressFromLatLng(
                        latitude: report.lat,
                        longitude: report.lng,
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
                    SizedBox(height: sizer.h(12)),
                    Row(
                      children: [
                        Container(
                          width: sizer.w(40),
                          height: sizer.w(40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.grey2,
                            image:
                                report.user?.profilePicture?.isNotEmpty == true
                                ? DecorationImage(
                                    image: NetworkImage(
                                      report.user?.profilePicture ?? '',
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: report.user?.profilePicture?.isEmpty == true
                              ? Icon(
                                  Icons.person,
                                  size: sizer.w(24),
                                  color: AppColors.greyText3,
                                )
                              : null,
                        ),
                        SizedBox(width: sizer.w(12)),
                        // User name
                        Expanded(
                          child: AppText(
                            text: report.user?.fullName ?? '',
                            fontSize: sizer.w(14),
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: sizer.h(15)),

                    /// INCIDENT TYPE TAGS
                    if (report.incidentType?.isNotEmpty == true)
                      Wrap(
                        spacing: sizer.w(8),
                        runSpacing: sizer.w(8),
                        children: report.incidentType!.map((type) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: sizer.w(12),
                              vertical: sizer.h(6),
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightRed, // Light pink
                              borderRadius: BorderRadius.circular(sizer.w(14)),
                            ),
                            child: AppText(
                              text: "${type.icon ?? ''} ${type.name ?? ''}",
                              fontSize: sizer.w(12),
                              fontWeight: FontWeight.w600,
                              color: AppColors.red,
                            ),
                          );
                        }).toList(),
                      ),

                    SizedBox(height: sizer.h(12)),

                    /// DESCRIPTION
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
                          SizedBox(height: sizer.h(12)),
                          SizedBox(
                            height: sizer.h(74),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount:
                                  (report.photoEvidence != null &&
                                      report.photoEvidence!.isNotEmpty)
                                  ? report.photoEvidence!.length
                                  : 1, // 👈 dummy image count
                              separatorBuilder: (_, __) =>
                                  SizedBox(width: sizer.w(8)),
                              itemBuilder: (context, index) {
                                final imageUrl =
                                    (report.photoEvidence != null &&
                                        report.photoEvidence!.isNotEmpty)
                                    ? report.photoEvidence![index]
                                    : null;

                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    sizer.w(8),
                                  ),
                                  child: imageUrl != null
                                      ? CacheImage(
                                          image: imageUrl,
                                          width: sizer.w(110),
                                          height: sizer.h(74),
                                          fit: BoxFit.cover,
                                        )
                                      : _dummyImage(sizer),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: sizer.h(8)),
                          // Timestamp
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppText(
                              text: DateFormater.formatMemberSince(
                                report.createdAt ?? '',
                              ),
                              fontSize: sizer.w(12),
                              fontWeight: FontWeight.w500,
                              color: AppColors.grey1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _dummyImage(AppSizer sizer) {
  return Container(
    width: sizer.w(110),
    height: sizer.h(74),
    color: AppColors.grey2,
    child: SvgPicture.asset(AppSvgs.redZone, fit: BoxFit.scaleDown),
  );
}
