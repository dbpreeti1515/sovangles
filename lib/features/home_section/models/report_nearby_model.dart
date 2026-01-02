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
  final String id;
  final int gridCount;
  final double lng;
  final double lat;
  final String gridColor;

  ReportNearbyData({
    required this.id,
    required this.gridCount,
    required this.lng,
    required this.lat,
    required this.gridColor,
  });

  factory ReportNearbyData.fromJson(Map<String, dynamic> json) {
    return ReportNearbyData(
      id: json["_id"] ?? "",
      gridCount: json["gridCount"] ?? 0,
      lng: _toDouble(json["lng"]),
      lat: _toDouble(json["lat"]),
      gridColor: json["gridColor"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "gridCount": gridCount,
      "lng": lng,
      "lat": lat,
      "gridColor": gridColor,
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
