class RouteReportModel {
  bool? status;
  String? message;
  List<RouteReportData>? data;

  RouteReportModel({this.status, this.message, this.data});

  RouteReportModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <RouteReportData>[];
      json['data'].forEach((v) {
        data!.add(RouteReportData.fromJson(v));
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

class RouteReportData {
  String? sId;
  String? category;
  List<IncidentType>? incidentType;
  String? description;
  String? createdAt;
  RouteReportUser? user;
  String? supportStatus;
  double? lng;
  double? lat;
  List<String>? photoEvidence;

  RouteReportData({
    this.sId,
    this.category,
    this.incidentType,
    this.description,
    this.createdAt,
    this.user,
    this.supportStatus,
    this.lng,
    this.lat,
    this.photoEvidence,
  });

  RouteReportData.fromJson(Map<String, dynamic> json) {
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
    user = json['user'] != null ? RouteReportUser.fromJson(json['user']) : null;
    supportStatus = json['supportStatus'];

    final dynamic lngValue = json['lng'];
    final dynamic latValue = json['lat'];

    if (lngValue != null) {
      lng = lngValue is double ? lngValue : (lngValue as num).toDouble();
    }
    if (latValue != null) {
      lat = latValue is double ? latValue : (latValue as num).toDouble();
    }

    if (json['photoEvidence'] != null) {
      photoEvidence = <String>[];
      json['photoEvidence'].forEach((v) {
        photoEvidence!.add(v.toString());
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['category'] = category;
    if (incidentType != null) {
      data['incidentType'] = incidentType!.map((v) => v.toJson()).toList();
    }
    data['description'] = description;
    data['createdAt'] = createdAt;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    data['supportStatus'] = supportStatus;
    data['lng'] = lng;
    data['lat'] = lat;
    if (photoEvidence != null) {
      data['photoEvidence'] = photoEvidence;
    }
    return data;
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

class RouteReportUser {
  String? sId;
  String? fullName;
  String? profilePicture;

  RouteReportUser({this.sId, this.fullName, this.profilePicture});

  RouteReportUser.fromJson(Map<String, dynamic> json) {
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
