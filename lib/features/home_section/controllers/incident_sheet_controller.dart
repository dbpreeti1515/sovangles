import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/features/home_section/widgets/incident_sheet.dart';

class IncidentSheetController extends GetxController {
  final formKey = GlobalKey<FormState>();
  // Location data
  final RxString locationName = "Westheimer Rd.".obs;
  final RxString locationAddress = "Santa Ana, Illinois 85486".obs;
  final RxString timeAgo = "3 day ago".obs;
  final Rx<TextEditingController> descriptionController =
      Rx<TextEditingController>(TextEditingController());
  // Incident tags
  final RxList<String> incidentTags = [
    "High Risk",
    "🗣️ Harassment",
    "👜 Theft/ Robber",
    "�‍♂️ Assault",
    "👮‍♂️ Rape",
    "👮‍♂️ Kidnapping",
    "👮‍♂️ Human Trafficking",
    "�‍♂️ Drug Trafficking",
    "👮‍♂️ Terrorism",
    "👮‍♂️ Cybercrime",
    "�‍♂️ Organized Crime",
    "👮‍♂️ Corruption",
    "👮‍♂️ Other",
  ].obs;

  // Incident reports list
  final RxList<IncidentReport> incidents = <IncidentReport>[
    IncidentReport(
      userName: "Liam Paul",
      profileImageUrl:
          "https://images.pexels.com/photos/1091659/pexels-photo-1091659.jpeg?_gl=1*1au0mz*_ga*MTgwMzc4OTYxMC4xNzYyMzI3NjQ2*_ga_8JE65Q40S6*czE3NjIzMjc2NDYkbzEkZzEkdDE3NjIzMjg2ODIkajI1JGwwJGgw",
      incidentType: "🗣️ Harassment",
      comment:
          "Someone kept catcalling me while I was walking home. It was uncomfortable and scary",
      imageUrl:
          "https://tse1.mm.bing.net/th/id/OIP.GsgWybFpvx5kQR-Y8IR02AHaE8?w=6016&h=4016&rs=1&pid=ImgDetMain&o=7&rm=3",
      timestamp: "Friday 5:55pm",
    ),
    IncidentReport(
      userName: "Jane Cooper",
      profileImageUrl:
          "https://images.pexels.com/photos/769772/pexels-photo-769772.jpeg?_gl=1*1k595qx*_ga*MTgwMzc4OTYxMC4xNzYyMzI3NjQ2*_ga_8JE65Q40S6*czE3NjIzMjc2NDYkbzEkZzEkdDE3NjIzMjg1OTgkajQ5JGwwJGgw",
      incidentType: "👜 Theft/ Robber",
      comment:
          "My bag was snatched near the metro station around 8 PM. The area felt unsafe",
      timestamp: "Today 6:55pm",
    ),
  ].obs;

  // Track like/dislike states for each incident
  final RxMap<int, bool> likedIncidents = <int, bool>{}.obs;
  final RxMap<int, bool> dislikedIncidents = <int, bool>{}.obs;

  // Toggle like for an incident
  void toggleLike(int index) {
    if (index >= incidents.length) return;

    if (likedIncidents[index] == true) {
      likedIncidents.remove(index);
    } else {
      likedIncidents[index] = true;
      dislikedIncidents.remove(index); // Remove dislike if exists
    }
  }

  // Toggle dislike for an incident
  void toggleDislike(int index) {
    if (index >= incidents.length) return;

    if (dislikedIncidents[index] == true) {
      dislikedIncidents.remove(index);
    } else {
      dislikedIncidents[index] = true;
      likedIncidents.remove(index); // Remove like if exists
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
  void updateIncidents(List<IncidentReport> newIncidents) {
    incidents.value = newIncidents;
  }

  // Add new incident
  void addIncident(IncidentReport incident) {
    incidents.add(incident);
  }
}
