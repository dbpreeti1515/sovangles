class UserOverviewModel {
  bool? status;
  String? message;
  UserOverviewData? data;

  UserOverviewModel({this.status, this.message, this.data});

  UserOverviewModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null
        ? UserOverviewData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class UserOverviewData {
  String? id;
  String? fullName;
  int? totalReports;
  String? trust;
  int? totalVotes;
  int? totalScore;
  bool? identityVerified;
  String? joiningDate;
  String? profileImage;
  Location? location;
  int? maxPoints;

  UserOverviewData({
    this.id,
    this.fullName,
    this.totalReports,
    this.trust,
    this.totalVotes,
    this.totalScore,
    this.identityVerified,
    this.joiningDate,
    this.profileImage,
    this.location,
    this.maxPoints,
  });

  UserOverviewData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['fullName'];
    totalReports = json['totalReports'];
    trust = json['trust'];
    totalVotes = json['totalVotes'];
    totalScore = json['totalScore'];
    identityVerified = json['identityVerified'];
    joiningDate = json['joiningDate'];
    profileImage = json['profileImage'];
    location = json['location'] != null
        ? Location.fromJson(json['location'])
        : null;
    maxPoints = json['maxPoints'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullName'] = fullName;
    data['totalReports'] = totalReports;
    data['trust'] = trust;
    data['totalVotes'] = totalVotes;
    data['totalScore'] = totalScore;
    data['identityVerified'] = identityVerified;
    data['joiningDate'] = joiningDate;
    data['profileImage'] = profileImage;
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['maxPoints'] = maxPoints;
    return data;
  }
}

class Location {
  double? lng;
  double? lat;

  Location({this.lng, this.lat});

  Location.fromJson(Map<String, dynamic> json) {
    lng = json['lng'];
    lat = json['lat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lng'] = lng;
    data['lat'] = lat;
    return data;
  }
}
