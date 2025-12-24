import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../models/route_report_model.dart';
import '../repository/home_repo.dart';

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
  final RxList<String> incidentTags = ["High Risk"].obs;

  // Incident reports list
  final RxList<RouteReportData> incidents = <RouteReportData>[].obs;

  // Track like/dislike states for each incident
  final RxMap<int, bool> likedIncidents = <int, bool>{}.obs;
  final RxMap<int, bool> dislikedIncidents = <int, bool>{}.obs;

  // Track loading states for like/dislike
  final RxMap<int, bool> isLiking = <int, bool>{}.obs;
  final RxMap<int, bool> isDisliking = <int, bool>{}.obs;

  // Toggle like for an incident
  Future<void> toggleLike(int index) async {
    if (index >= incidents.length) return;
    if (isLiking[index] == true)
      return; // Prevent multiple simultaneous requests

    final incident = incidents[index];
    if (incident.sId == null || incident.sId!.isEmpty) return;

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
      final response = await homeRepo.reportSupport(incident.sId!, 'like');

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
    if (isDisliking[index] == true)
      return; // Prevent multiple simultaneous requests

    final incident = incidents[index];
    if (incident.sId == null || incident.sId!.isEmpty) return;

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
      final response = await homeRepo.reportSupport(incident.sId!, 'dislike');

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

  // Update incidents list
  void updateIncidents(List<RouteReportData> newIncidents) {
    incidents.value = newIncidents;
  }

  // Add new incident
  void addIncident(RouteReportData incident) {
    incidents.add(incident);
  }
}
