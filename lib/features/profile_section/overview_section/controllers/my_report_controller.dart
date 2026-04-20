import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sovangels/features/profile_section/overview_section/models/my_history_model.dart';
import 'package:sovangels/features/profile_section/profile_repo/profile_repo.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';

class MyReportController extends GetxController {
  // ------------------- Repositories -----------------------------
  final ProfileRepo _repo = ProfileRepo();

  // ------------------- Variables -----------------------------
  final RxBool isLoading = false.obs;
  final RxBool isLoadMore = false.obs;
  final RxBool hasMoreData = true.obs;
  int page = 1;
  final int limit = 10;
  final ScrollController scrollController = ScrollController();
  var history = Rxn<MyHistoryModel>();

  // ------------------- onInit -----------------------------
  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        if (!isLoading.value && !isLoadMore.value && hasMoreData.value) {
          getMyReports();
        }
      }
    });
    getMyReports();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  // ------------------- Methods -----------------------------

  Future<void> getMyReports({bool isRefresh = false}) async {
    if (isRefresh) {
      page = 1;
      hasMoreData.value = true;
    }

    if (!hasMoreData.value) return;

    try {
      if (page == 1) {
        isLoading.value = true;
      } else {
        isLoadMore.value = true;
      }

      final response = await _repo.getMyReports(page: page, limit: limit);
      if (response['status'] == true) {
        final newData = MyHistoryModel.fromJson(response);

        if (page == 1) {
          history.value = newData;
        } else {
          final List<ReportData> currentData = history.value?.data ?? [];
          final List<ReportData> incomingData = newData.data ?? [];

          final Set<String> existingIds = currentData
              .map((e) => e.id ?? "")
              .toSet();

          final List<ReportData> uniqueIncomingData = incomingData
              .where((report) => !existingIds.contains(report.id ?? ""))
              .toList();

          history.value = MyHistoryModel(
            status: newData.status,
            message: newData.message,
            data: [...currentData, ...uniqueIncomingData],
            pagination: newData.pagination,
          );
        }

        if (newData.pagination != null) {
          final totalPages = newData.pagination!.totalPages ?? 1;
          final currentPage = newData.pagination!.currentPage ?? page;

          if (currentPage < totalPages) {
            page++;
            hasMoreData.value = true;
          } else {
            hasMoreData.value = false;
          }
        } else {
          hasMoreData.value = false;
        }
      }
    } catch (e) {
      log("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${e.toString()}");
    } finally {
      isLoading.value = false;
      isLoadMore.value = false;
    }
  }

  // ------------------- Delete Report -----------------------------
  Future<void> deleteReport({
    required BuildContext context,
    required String id,
  }) async {
    try {
      context.loaderOverlay.show();
      final response = await _repo.deleteMyReport(id);
      if (response['status'] == true) {
        // Remove the report from the local list immediately
        if (history.value != null && history.value!.data != null) {
          final updatedData = history.value!.data!
              .where((report) => report.id != id)
              .toList();

          history.value = MyHistoryModel(
            status: history.value!.status,
            message: history.value!.message,
            data: updatedData,
            pagination: history.value!.pagination,
          );
        }

        if (context.mounted) {
          AppSnackBar.showSnackbar(
            context: context,
            message: response["message"] ?? 'Report deleted successfully!.',
          );
          context.pop();
        }
      }
    } catch (e) {
      log("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${e.toString()}");
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }
}
