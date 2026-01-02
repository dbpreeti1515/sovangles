import '../../../utils/constants/enums.dart';

class NearbyAlertsModel {
  final bool status;
  final List<NearbyAlertUser> data;

  NearbyAlertsModel({required this.status, required this.data});

  factory NearbyAlertsModel.fromJson(Map<String, dynamic> json) {
    return NearbyAlertsModel(
      status: json["status"] ?? false,
      data: (json["data"] as List<dynamic>? ?? [])
          .map((e) => NearbyAlertUser.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": data.map((e) => e.toJson()).toList(),
  };
}

// -------------------------------------------------


class NearbyAlertUser {
  final String id;
  final String fullName;
  final String profileImage;
  final double trustScorePercent;
  final AlertLocation? location;
  final String status;
  final String sosId;
  final String chatRoomId;

  // 🔹 ENUM FIELD
  final ChatRequestStatus chatRequestStatus;

  NearbyAlertUser({
    required this.id,
    required this.fullName,
    required this.profileImage,
    required this.trustScorePercent,
    required this.location,
    required this.status,
    required this.sosId,
    required this.chatRoomId,
    required this.chatRequestStatus,
  });

  factory NearbyAlertUser.fromJson(Map<String, dynamic> json) {
    return NearbyAlertUser(
      id: json["id"] ?? "",
      fullName: json["fullName"] ?? "",
      profileImage: json["profileImage"] ?? "",
      trustScorePercent:
      (json["trustScorePercent"] as num?)?.toDouble() ?? 0.0,
      location: json["location"] != null
          ? AlertLocation.fromJson(json["location"])
          : null,
      status: json["status"] ?? "",
      sosId: json["sosId"] ?? "",
      chatRoomId: json["chatRoomId"] ?? "",

      // ✅ ENUM MAPPING
      chatRequestStatus:
      ChatRequestStatusX.fromString(json["chatRequestStatus"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "fullName": fullName,
    "profileImage": profileImage,
    "trustScorePercent": trustScorePercent,
    "location": location?.toJson(),
    "status": status,
    "sosId": sosId,
    "chatRoomId": chatRoomId,
    // 🔹 enum → string
    "chatRequestStatus": chatRequestStatus.value,
  };
  NearbyAlertUser copyWith({
    ChatRequestStatus? chatRequestStatus,
  }) {
    return NearbyAlertUser(
      id: id,
      fullName: fullName,
      profileImage: profileImage,
      trustScorePercent: trustScorePercent,
      location: location,
      status: status,
      sosId: sosId,
      chatRoomId: chatRoomId,
      chatRequestStatus: chatRequestStatus ?? this.chatRequestStatus,
    );
  }

}



// -------------------------------------------------

class AlertLocation {
  final String type;
  final List<double> coordinates;
  final String fullAddress;

  AlertLocation({
    required this.type,
    required this.coordinates,
    required this.fullAddress,
  });

  factory AlertLocation.fromJson(Map<String, dynamic> json) {
    return AlertLocation(
      type: json["type"] ?? "",
      coordinates: (json["coordinates"] as List<dynamic>? ?? [])
          .map((e) => (e as num).toDouble())
          .toList(),
      fullAddress: json["fullAddress"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "type": type,
    "coordinates": coordinates,
    "fullAddress": fullAddress,
  };
}
extension ChatRequestStatusX on ChatRequestStatus {
  /// enum → API string
  String get value {
    switch (this) {
      case ChatRequestStatus.notRequested:
        return 'not_requested';
      case ChatRequestStatus.pending:
        return 'pending';
      case ChatRequestStatus.active:
        return 'active';
      case ChatRequestStatus.rejected:
        return 'rejected';
    }
  }

  /// API string → enum
  static ChatRequestStatus fromString(String? status) {
    switch (status) {
      case 'pending':
        return ChatRequestStatus.pending;
      case 'active':
        return ChatRequestStatus.active;
      case 'rejected':
        return ChatRequestStatus.rejected;
      default:
        return ChatRequestStatus.notRequested;
    }
  }
}
