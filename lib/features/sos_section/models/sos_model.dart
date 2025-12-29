class SosModel {
  bool? status;
  SosData? data;

  SosModel({this.status, this.data});

  SosModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? SosData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SosData {
  String? sosId;
  int? nearbyUsersCount;
  int? emergencyContactsCount;
  String? createdAt;

  SosData({
    this.sosId,
    this.nearbyUsersCount,
    this.emergencyContactsCount,
    this.createdAt,
  });

  SosData.fromJson(Map<String, dynamic> json) {
    sosId = json['sosId'];
    nearbyUsersCount = json['nearbyUsersCount'];
    emergencyContactsCount = json['emergencyContactsCount'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sosId'] = sosId;
    data['nearbyUsersCount'] = nearbyUsersCount;
    data['emergencyContactsCount'] = emergencyContactsCount;
    data['createdAt'] = createdAt;
    return data;
  }
}
