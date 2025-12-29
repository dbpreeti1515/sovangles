class GetReportDetailModel {
  bool? status;
  String? message;
  List<ReportDetailData>? data;

  GetReportDetailModel({this.status, this.message, this.data});

  GetReportDetailModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] == true;
    message = json['message'];

    if (json['data'] != null) {
      data = (json['data'] as List)
          .map((e) => ReportDetailData.fromJson(e))
          .toList();
    } else {
      data = [];
    }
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
  String? sId;
  String? category;
  List<IncidentType>? incidentType;
  String? description;
  String? createdAt;
  double? distance;
  User? user;

  /// ✅ FIXED: now String instead of bool
  /// values: "like", "dislike", null
  String? supportStatus;

  List<String>? photoEvidence;
  double? lng;
  double? lat;

  ReportDetailData({
    this.sId,
    this.category,
    this.incidentType,
    this.description,
    this.createdAt,
    this.distance,
    this.user,
    this.supportStatus,
    this.photoEvidence,
    this.lng,
    this.lat,
  });

  ReportDetailData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    category = json['category'];

    incidentType =
        (json['incidentType'] as List<dynamic>?)
            ?.map((e) => IncidentType.fromJson(e))
            .toList() ??
        [];

    description = json['description'];
    createdAt = json['createdAt'];

    /// ✅ SAFE NUMBER PARSING
    final distanceValue = json['distance'];
    distance = distanceValue is num ? distanceValue.toDouble() : null;

    user = json['user'] != null ? User.fromJson(json['user']) : null;

    /// ✅ FIX: String parsing instead of bool cast
    supportStatus = json['supportStatus']?.toString();

    photoEvidence =
        (json['photoEvidence'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    lng = (json['lng'] as num?)?.toDouble();
    lat = (json['lat'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'category': category,
      'incidentType': incidentType?.map((e) => e.toJson()).toList(),
      'description': description,
      'createdAt': createdAt,
      'distance': distance,
      'user': user?.toJson(),
      'supportStatus': supportStatus,
      'photoEvidence': photoEvidence,
      'lng': lng,
      'lat': lat,
    };
  }
}

class IncidentType {
  String? sId;
  String? name;
  String? icon;
  String? image;

  IncidentType({this.sId, this.name, this.icon, this.image});

  IncidentType.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    icon = json['icon'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    return {'_id': sId, 'name': name, 'icon': icon, 'image': image};
  }
}

class User {
  String? sId;
  String? fullName;
  String? profilePicture;

  User({this.sId, this.fullName, this.profilePicture});

  User.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    profilePicture = json['profilePicture'];
  }

  Map<String, dynamic> toJson() {
    return {'_id': sId, 'fullName': fullName, 'profilePicture': profilePicture};
  }
}
