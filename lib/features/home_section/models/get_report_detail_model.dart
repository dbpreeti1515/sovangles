class GetReportDetailModel {
  bool? status;
  String? message;
  List<ReportDetailData>? data;

  GetReportDetailModel({this.status, this.message, this.data});

  factory GetReportDetailModel.fromJson(Map<String, dynamic> json) {
    return GetReportDetailModel(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? List<ReportDetailData>.from(
              (json['data'] as List).map((e) => ReportDetailData.fromJson(e)),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class ReportDetailData {
  String? id;
  String? category;
  List<IncidentType>? incidentType;
  String? description;
  String? createdAt;
  double? distance;
  List<String>? photoEvidence;
  double? lng;
  double? lat;

  ReportDetailData({
    this.id,
    this.category,
    this.incidentType,
    this.description,
    this.createdAt,
    this.distance,
    this.photoEvidence,
    this.lng,
    this.lat,
  });

  factory ReportDetailData.fromJson(Map<String, dynamic> json) {
    return ReportDetailData(
      id: json['_id'] as String?,
      category: json['category'] as String?,
      incidentType: json['incidentType'] != null
          ? List<IncidentType>.from(
              (json['incidentType'] as List).map(
                (e) => IncidentType.fromJson(e),
              ),
            )
          : [],
      description: json['description'] as String?,
      createdAt: json['createdAt'] as String?,

      /// 🔥 SAFE NUMBER PARSING
      distance: (json['distance'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      lat: (json['lat'] as num?)?.toDouble(),

      photoEvidence: json['photoEvidence'] != null
          ? List<String>.from(json['photoEvidence'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'category': category,
      'incidentType': incidentType?.map((e) => e.toJson()).toList(),
      'description': description,
      'createdAt': createdAt,
      'distance': distance,
      'photoEvidence': photoEvidence,
      'lng': lng,
      'lat': lat,
    };
  }
}

class IncidentType {
  String? id;
  String? name;
  String? icon;
  String? image;

  IncidentType({this.id, this.name, this.icon, this.image});

  factory IncidentType.fromJson(Map<String, dynamic> json) {
    return IncidentType(
      id: json['_id'] as String?,
      name: json['name'] as String?,
      icon: json['icon'] as String?,
      image: json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'icon': icon, 'image': image};
  }
}
