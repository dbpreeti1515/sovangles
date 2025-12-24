class GetReportDetailModel {
  bool? status;
  String? message;
  List<ReportDetailData>? data;

  GetReportDetailModel({this.status, this.message, this.data});

  GetReportDetailModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ReportDetailData>[];
      json['data'].forEach((v) {
        data!.add(ReportDetailData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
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
  bool? supportStatus;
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

    if (json['incidentType'] != null) {
      incidentType = <IncidentType>[];
      json['incidentType'].forEach((v) {
        incidentType!.add(IncidentType.fromJson(v));
      });
    }

    description = json['description'];
    createdAt = json['createdAt'];

    /// 🔥 SAFE NUMBER PARSING
    final dynamic distanceValue = json['distance'];
    distance = distanceValue is num ? distanceValue.toDouble() : null;

    user = json['user'] != null ? User.fromJson(json['user']) : null;
    supportStatus = json['supportStatus'] as bool?;

    photoEvidence = json['photoEvidence'] != null
        ? List<String>.from(json['photoEvidence'])
        : [];

    lng = (json['lng'] as num?)?.toDouble();
    lat = (json['lat'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'category': category,
      'incidentType': incidentType?.map((v) => v.toJson()).toList(),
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['icon'] = icon;
    data['image'] = image;
    return data;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['fullName'] = fullName;
    data['profilePicture'] = profilePicture;
    return data;
  }
}
