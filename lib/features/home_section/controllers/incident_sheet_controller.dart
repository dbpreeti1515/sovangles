import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/features/home_section/models/route_report_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

class IncidentSheetController extends GetxController {
  final formKey = GlobalKey<FormState>();
  late final HomeRepo homeRepo;

  IncidentSheetController({HomeRepo? homeRepo}) {
    this.homeRepo = homeRepo ?? HomeRepo();
  }

  @visibleForTesting
  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  final RxString timeAgo = "3 day ago".obs;
  final Rx<TextEditingController> descriptionController =
      TextEditingController().obs;

  /// Incident tags
  final RxList<String> incidentTags = <String>[].obs;

  /// Incidents list (RouteReportData / ReportDetailData)
  final RxList<dynamic> incidents = <dynamic>[].obs;

  /// 🔥 SINGLE SOURCE OF TRUTH
  /// reportId -> "like" | "dislike" | null
  final RxMap<String, String?> supportStatusById = <String, String?>{}.obs;

  /// Loading states
  final RxSet<String> liking = <String>{}.obs;
  final RxSet<String> disliking = <String>{}.obs;

  // --------------------------------------------------
  // Helpers
  // --------------------------------------------------

  String? _getReportId(dynamic incident) {
    if (incident is RouteReportData) return incident.sId;
    if (incident is ReportDetailData) return incident.sId;
    return null;
  }

  String? _getSupportStatus(dynamic incident) {
    if (incident is RouteReportData) return incident.supportStatus;
    if (incident is ReportDetailData) return incident.supportStatus;
    return null;
  }

  // --------------------------------------------------
  // Init from API
  // --------------------------------------------------

  void updateRouteReportIncidents(List<RouteReportData> newIncidents) {
    incidents.assignAll(newIncidents);
    _initSupportStatusFromApi();
  }

  void updateSingleIncident(dynamic incident) {
    incidents.assignAll([incident]);
    _initSupportStatusFromApi();
  }

  void _initSupportStatusFromApi() {
    supportStatusById.clear();

    for (final incident in incidents) {
      final id = _getReportId(incident);
      final status = _getSupportStatus(incident);

      if (id != null && status != null && status.isNotEmpty) {
        supportStatusById[id] = status; // "like" or "dislike"
      }
    }
  }

  // Public method to initialize support status from API
  void initSupportStatusFromApi() {
    _initSupportStatusFromApi();
  }

  // --------------------------------------------------
  // UI helpers
  // --------------------------------------------------

  bool isLiked(String reportId) => supportStatusById[reportId] == 'like';

  bool isDisliked(String reportId) => supportStatusById[reportId] == 'dislike';

  // --------------------------------------------------
  // Actions
  // --------------------------------------------------

  Future<void> toggleLike(dynamic incident) async {
    final reportId = _getReportId(incident);
    if (reportId == null || liking.contains(reportId)) return;

    liking.add(reportId);

    final previous = supportStatusById[reportId];

    /// Optimistic update
    supportStatusById[reportId] = previous == 'like' ? null : 'like';

    try {
      final response = await homeRepo.reportSupport(reportId, 'like');

      if (response['status'] != true) {
        supportStatusById[reportId] = previous;
        showToast(response['message'] ?? 'Failed to like report');
      }
    } catch (_) {
      supportStatusById[reportId] = previous;
      // Fluttertoast.showToast(msg: 'Failed to like report. Please try again.');
    } finally {
      liking.remove(reportId);
    }
  }

  Future<void> toggleDislike(dynamic incident) async {
    final reportId = _getReportId(incident);
    if (reportId == null || disliking.contains(reportId)) return;

    disliking.add(reportId);

    final previous = supportStatusById[reportId];

    /// Optimistic update
    supportStatusById[reportId] = previous == 'dislike' ? null : 'dislike';

    try {
      final response = await homeRepo.reportSupport(reportId, 'dislike');

      if (response['status'] != true) {
        supportStatusById[reportId] = previous;
        showToast(response['message'] ?? 'Failed to dislike report');
      }
    } catch (_) {
      supportStatusById[reportId] = previous;
      // Fluttertoast.showToast(
      //   msg: 'Failed to dislike report. Please try again.',
      // );
    } finally {
      disliking.remove(reportId);
    }
  }
}
