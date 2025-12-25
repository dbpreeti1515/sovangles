import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sovangels/features/home_section/models/get_report_detail_model.dart';
import 'package:sovangels/features/home_section/models/route_report_model.dart';
import 'package:sovangels/features/home_section/repository/home_repo.dart';

class IncidentSheetController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final HomeRepo homeRepo = HomeRepo();

  // Location data
  final RxString locationName = "Westheimer Rd.".obs;
  final RxString locationAddress = "Santa Ana, Illinois 85486".obs;
  final RxString timeAgo = "3 day ago".obs;
  final Rx<TextEditingController> descriptionController =
      Rx<TextEditingController>(TextEditingController());
  // Incident tags
  final RxList<String> incidentTags = <String>[].obs;

  // Incident reports list - supports both RouteReportData and ReportDetailData
  final RxList<dynamic> incidents = <dynamic>[].obs;

  // Track like/dislike states for each incident
  final RxMap<int, bool> likedIncidents = <int, bool>{}.obs;
  final RxMap<int, bool> dislikedIncidents = <int, bool>{}.obs;

  // Track loading states for like/dislike
  final RxMap<int, bool> isLiking = <int, bool>{}.obs;
  final RxMap<int, bool> isDisliking = <int, bool>{}.obs;

  // Helper method to get report ID from either type
  String? _getReportId(dynamic incident) {
    if (incident is RouteReportData) {
      return incident.sId;
    } else if (incident is ReportDetailData) {
      return incident.sId;
    }
    return null;
  }

  // Toggle like for an incident
  Future<void> toggleLike(int index) async {
    if (index >= incidents.length) return;
    if (isLiking[index] == true) {
      return; // Prevent multiple simultaneous requests
    }

    final incident = incidents[index];
    final reportId = _getReportId(incident);
    if (reportId == null || reportId.isEmpty) return;

    final wasLiked = likedIncidents[index] == true;

    // Optimistically update UI
    if (wasLiked) {
      likedIncidents.remove(index);
    } else {
      likedIncidents[index] = true;
      dislikedIncidents.remove(index); // Remove dislike if exists
    }
    isLiking[index] = true;

    try {
      final response = await homeRepo.reportSupport(reportId, 'like');

      if (response['status'] == true) {
        // API call successful, UI already updated
      } else {
        // Revert UI change on failure
        if (wasLiked) {
          likedIncidents[index] = true;
        } else {
          likedIncidents.remove(index);
        }
        Fluttertoast.showToast(
          msg: response['message'] ?? 'Failed to like report',
        );
      }
    } catch (e) {
      // Revert UI change on error
      if (wasLiked) {
        likedIncidents[index] = true;
      } else {
        likedIncidents.remove(index);
      }
      Fluttertoast.showToast(msg: 'Failed to like report. Please try again.');
    } finally {
      isLiking.remove(index);
    }
  }

  // Toggle dislike for an incident
  Future<void> toggleDislike(int index) async {
    if (index >= incidents.length) return;
    if (isDisliking[index] == true) {
      return; // Prevent multiple simultaneous requests
    }

    final incident = incidents[index];
    final reportId = _getReportId(incident);
    if (reportId == null || reportId.isEmpty) return;

    final wasDisliked = dislikedIncidents[index] == true;

    // Optimistically update UI
    if (wasDisliked) {
      dislikedIncidents.remove(index);
    } else {
      dislikedIncidents[index] = true;
      likedIncidents.remove(index); // Remove like if exists
    }
    isDisliking[index] = true;

    try {
      final response = await homeRepo.reportSupport(reportId, 'dislike');

      if (response['status'] == true) {
        // API call successful, UI already updated
      } else {
        // Revert UI change on failure
        if (wasDisliked) {
          dislikedIncidents[index] = true;
        } else {
          dislikedIncidents.remove(index);
        }
        Fluttertoast.showToast(
          msg: response['message'] ?? 'Failed to dislike report',
        );
      }
    } catch (e) {
      // Revert UI change on error
      if (wasDisliked) {
        dislikedIncidents[index] = true;
      } else {
        dislikedIncidents.remove(index);
      }
      Fluttertoast.showToast(
        msg: 'Failed to dislike report. Please try again.',
      );
    } finally {
      isDisliking.remove(index);
    }
  }

  bool isLiked(int index) => likedIncidents[index] == true;
  bool isDisliked(int index) => dislikedIncidents[index] == true;

  // Update location data
  void updateLocation(String name, String address, String timeAgoText) {
    locationName.value = name;
    locationAddress.value = address;
    timeAgo.value = timeAgoText;
  }

  // Update incidents list - supports both types
  void updateIncidents(List<dynamic> newIncidents) {
    incidents.value = newIncidents;
  }

  // Add new incident - supports both types
  void addIncident(dynamic incident) {
    incidents.add(incident);
  }

  // Update incidents from RouteReportData list
  void updateRouteReportIncidents(List<RouteReportData> newIncidents) {
    incidents.value = newIncidents;
  }

  // Update incidents from ReportDetailData list
  void updateReportDetailIncidents(List<ReportDetailData> newIncidents) {
    incidents.value = newIncidents;
  }
}
