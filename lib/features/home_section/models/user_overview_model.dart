class UserOverviewModel {
  bool? status;
  String? message;
  UserOverviewData? data;

  UserOverviewModel({this.status, this.message, this.data});

  factory UserOverviewModel.fromJson(Map<String, dynamic> json) {
    return UserOverviewModel(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? UserOverviewData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message, 'data': data?.toJson()};
  }
}

class UserOverviewData {
  String? id;
  String? fullName;
  int? totalReports;
  String? trust;
  int? totalVotes;
  int? totalScore;
  IdentityVerification? identityVerification;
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
    this.identityVerification,
    this.joiningDate,
    this.profileImage,
    this.location,
    this.maxPoints,
  });

  factory UserOverviewData.fromJson(Map<String, dynamic> json) {
    return UserOverviewData(
      id: json['id'] as String?,
      fullName: json['fullName'] as String?,
      totalReports: json['totalReports'] as int?,
      trust: json['trust'] as String?,
      totalVotes: json['totalVotes'] as int?,
      totalScore: json['totalScore'] as int?,
      identityVerification: json['identityVerification'] != null
          ? IdentityVerification.fromJson(json['identityVerification'])
          : null,
      joiningDate: json['joiningDate'] as String?,
      profileImage: json['profileImage'] as String?,
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
      maxPoints: json['maxPoints'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'totalReports': totalReports,
      'trust': trust,
      'totalVotes': totalVotes,
      'totalScore': totalScore,
      'identityVerification': identityVerification?.toJson(),
      'joiningDate': joiningDate,
      'profileImage': profileImage,
      'location': location?.toJson(),
      'maxPoints': maxPoints,
    };
  }
}

class IdentityVerification {
  String? status;
  String? sessionId;
  String? reason;
  String? submittedAt;
  String? reviewedAt;

  IdentityVerification({
    this.status,
    this.sessionId,
    this.reason,
    this.submittedAt,
    this.reviewedAt,
  });

  factory IdentityVerification.fromJson(Map<String, dynamic> json) {
    return IdentityVerification(
      status: json['status']?.toString(),
      sessionId: json['sessionId']?.toString(),
      reason: json['reason']?.toString(),
      submittedAt: json['submittedAt']?.toString(),
      reviewedAt: json['reviewedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'sessionId': sessionId,
      'reason': reason,
      'submittedAt': submittedAt,
      'reviewedAt': reviewedAt,
    };
  }
}

class Location {
  double? lng;
  double? lat;

  Location({this.lng, this.lat});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lng: (json['lng'] as num?)?.toDouble(),
      lat: (json['lat'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'lng': lng, 'lat': lat};
  }
}
