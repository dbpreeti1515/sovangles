import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';
import 'package:sovangels/utils/constants/app_colors.dart';

class IncidentSheetController extends GetxController {
  // Location data
  final RxString locationName = "Westheimer Rd.".obs;
  final RxString locationAddress = "Santa Ana, Illinois 85486".obs;
  final RxString timeAgo = "3 day ago".obs;

  // Incident tags
  final RxList<Map<String, dynamic>> incidentTags = [
    {
      "label": "High Risk",
      "color": AppColors.redAlertText,
      "bgColor": const Color(0xFFFFEBEE),
      "icon": null,
    },
    {
      "label": "Harassment",
      "color": AppColors.blueText,
      "bgColor": AppColors.blueText2,
      "icon": Icons.lightbulb_outline,
    },
    {
      "label": "Theft/ Robber",
      "color": AppColors.brownText,
      "bgColor": AppColors.orangeContainer,
      "icon": Icons.shopping_bag_outlined,
    },
  ].obs;

  // Incident reports list
  final RxList<IncidentReport> incidents = <IncidentReport>[
    IncidentReport(
      userName: "Liam Paul",
      profileImageUrl: "",
      incidentType: "Harassment",
      comment:
          "Someone kept catcalling me while I was walking home. It was uncomfortable and scary",
      imageUrl: "",
      timestamp: "Friday 5:55pm",
      upvotes: 0,
      downvotes: 0,
    ),
    IncidentReport(
      userName: "Jane Cooper",
      profileImageUrl: "",
      incidentType: "Theft/Robber",
      comment:
          "My bag was snatched near the metro station around 8 PM. The area felt unsafe",
      timestamp: "Today 6:55pm",
      upvotes: 0,
      downvotes: 0,
    ),
  ].obs;

  // Track like/dislike states for each incident
  final RxMap<int, String> incidentReactions = <int, String>{}.obs; // 'like', 'dislike', or ''

  // Helper function to get tag color and icon
  Map<String, dynamic> getTagStyle(String incidentType) {
    if (incidentType == "Harassment") {
      return {
        "color": AppColors.blueText,
        "bgColor": AppColors.blueText2,
        "icon": Icons.lightbulb_outline,
      };
    } else if (incidentType == "Theft/Robber" ||
        incidentType == "Theft/ Robber") {
      return {
        "color": AppColors.brownText,
        "bgColor": AppColors.orangeContainer,
        "icon": Icons.shopping_bag_outlined,
      };
    } else {
      return {
        "color": AppColors.redAlertText,
        "bgColor": const Color(0xFFFFEBEE),
        "icon": null,
      };
    }
  }

  // Toggle like for an incident
  void toggleLike(int index) {
    if (index >= incidents.length) return;
    
    final currentIncident = incidents[index];
    if (incidentReactions[index] == 'like') {
      incidentReactions.remove(index);
      incidents[index] = IncidentReport(
        userName: currentIncident.userName,
        profileImageUrl: currentIncident.profileImageUrl,
        incidentType: currentIncident.incidentType,
        comment: currentIncident.comment,
        imageUrl: currentIncident.imageUrl,
        timestamp: currentIncident.timestamp,
        upvotes: (currentIncident.upvotes - 1).clamp(0, double.infinity).toInt(),
        downvotes: currentIncident.downvotes,
      );
    } else {
      final wasDisliked = incidentReactions[index] == 'dislike';
      incidentReactions[index] = 'like';
      incidents[index] = IncidentReport(
        userName: currentIncident.userName,
        profileImageUrl: currentIncident.profileImageUrl,
        incidentType: currentIncident.incidentType,
        comment: currentIncident.comment,
        imageUrl: currentIncident.imageUrl,
        timestamp: currentIncident.timestamp,
        upvotes: currentIncident.upvotes + 1,
        downvotes: wasDisliked
            ? (currentIncident.downvotes - 1).clamp(0, double.infinity).toInt()
            : currentIncident.downvotes,
      );
    }
  }

  // Toggle dislike for an incident
  void toggleDislike(int index) {
    if (index >= incidents.length) return;
    
    final currentIncident = incidents[index];
    if (incidentReactions[index] == 'dislike') {
      incidentReactions.remove(index);
      incidents[index] = IncidentReport(
        userName: currentIncident.userName,
        profileImageUrl: currentIncident.profileImageUrl,
        incidentType: currentIncident.incidentType,
        comment: currentIncident.comment,
        imageUrl: currentIncident.imageUrl,
        timestamp: currentIncident.timestamp,
        upvotes: currentIncident.upvotes,
        downvotes: (currentIncident.downvotes - 1).clamp(0, double.infinity).toInt(),
      );
    } else {
      final wasLiked = incidentReactions[index] == 'like';
      incidentReactions[index] = 'dislike';
      incidents[index] = IncidentReport(
        userName: currentIncident.userName,
        profileImageUrl: currentIncident.profileImageUrl,
        incidentType: currentIncident.incidentType,
        comment: currentIncident.comment,
        imageUrl: currentIncident.imageUrl,
        timestamp: currentIncident.timestamp,
        upvotes: wasLiked
            ? (currentIncident.upvotes - 1).clamp(0, double.infinity).toInt()
            : currentIncident.upvotes,
        downvotes: currentIncident.downvotes + 1,
      );
    }
  }

  // Check if incident is liked
  bool isLiked(int index) {
    return incidentReactions[index] == 'like';
  }

  // Check if incident is disliked
  bool isDisliked(int index) {
    return incidentReactions[index] == 'dislike';
  }

  // Update location data
  void updateLocation(String name, String address, String timeAgoText) {
    locationName.value = name;
    locationAddress.value = address;
    timeAgo.value = timeAgoText;
  }

  // Update incidents list
  void updateIncidents(List<IncidentReport> newIncidents) {
    incidents.value = newIncidents;
  }

  // Add new incident
  void addIncident(IncidentReport incident) {
    incidents.add(incident);
  }
}

