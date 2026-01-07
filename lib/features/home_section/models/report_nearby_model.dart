class ReportNearbyModel {
  final bool status;
  final String message;
  final List<ReportNearbyData> data;

  ReportNearbyModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ReportNearbyModel.fromJson(Map<String, dynamic> json) {
    return ReportNearbyModel(
      status: json['status'] ?? false,
      message: json['message'] ?? "",
      data: json['data'] != null
          ? List<ReportNearbyData>.from(
              json['data'].map((x) => ReportNearbyData.fromJson(x)),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "message": message,
      "data": data.map((x) => x.toJson()).toList(),
    };
  }
}

class ReportNearbyData {
  final String id; // Derived from gridId since API doesn't provide _id
  final int reportCount; // Changed from gridCount to reportCount
  final double lng;
  final double lat;
  final String gridColor;
  final List<String> reportIds;
  final int gridId;

  ReportNearbyData({
    required this.id,
    required this.reportCount,
    required this.lng,
    required this.lat,
    required this.gridColor,
    required this.reportIds,
    required this.gridId,
  });

  factory ReportNearbyData.fromJson(Map<String, dynamic> json) {
    // Use gridId as id since API doesn't provide _id
    final gridIdValue = json["gridId"] ?? 0;
    return ReportNearbyData(
      id:
          json["_id"] ??
          gridIdValue
              .toString(), // Use gridId.toString() as fallback if _id not present
      reportCount: json["reportCount"] ?? 0, // Changed from gridCount
      lng: _toDouble(json["lng"]),
      lat: _toDouble(json["lat"]),
      gridColor: json["gridColor"] ?? "",
      reportIds: json["reports"] != null
          ? List<String>.from(json["reports"].map((x) => x.toString()))
          : [],
      gridId: gridIdValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "reportCount": reportCount, // Changed from gridCount
      "lng": lng,
      "lat": lat,
      "gridColor": gridColor,
      "reports": reportIds, // Changed from reportIds to reports to match API
      "gridId": gridId,
    };
  }

  /// Convert int/string/double → double safely
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
