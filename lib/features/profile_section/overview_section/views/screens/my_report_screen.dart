import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sovangels/features/profile_section/overview_section/views/widgets/history_widget.dart';
import 'package:sovangels/features/profile_section/overview_section/controllers/my_report_controller.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/components/loader/animation_refresh_indicator.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class MyReportScreen extends StatelessWidget {
  const MyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MyReportController controller = Get.put(MyReportController());
    final sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SimpleAppBar(title: AppStrings.myReports(context)),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingState(sizer);
        }

        final reports = controller.history.value?.data ?? [];

        if (reports.isEmpty) {
          return _buildEmptyState(context, sizer);
        }

        return LottiePullToRefresh(
          onRefresh: () async {
            await controller.getMyReports(isRefresh: true);
          },
          child: ListView.separated(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(sizer.w(20)),
            itemCount: reports.length + (controller.isLoadMore.value ? 1 : 0),
            separatorBuilder: (context, index) => SizedBox(height: sizer.h(16)),
            itemBuilder: (context, index) {
              if (index < reports.length) {
                return ReportCard(report: reports[index]);
              } else {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: sizer.h(16)),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.goldenAmber3,
                    ),
                  ),
                );
              }
            },
          ),
        );
      }),
    );
  }

  Widget _buildLoadingState(AppSizer sizer) {
    return ListView.separated(
      padding: EdgeInsets.all(sizer.w(20)),
      itemCount: 5,
      separatorBuilder: (context, index) => SizedBox(height: sizer.h(16)),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: sizer.h(180),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(sizer.w(12)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, AppSizer sizer) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(AppJsonImage.noData, height: sizer.h(200)),
          SizedBox(height: sizer.h(20)),
          AppText(
            text: AppStrings.noReportsFound(context),
            fontSize: sizer.w(18),
            fontWeight: FontWeight.w600,
            color: AppColors.shelterBlack,
          ),
          SizedBox(height: sizer.h(8)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sizer.w(40)),
            child: AppText(
              text: AppStrings.noReportsYet(context),
              fontSize: sizer.w(14),
              fontWeight: FontWeight.w400,
              color: AppColors.greyText,
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}
