class SosModel {
  bool? status;
  Data? data;

  SosModel({this.status, this.data});

  SosModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? sosId;
  int? nearbyUsersCount;
  int? emergencyContactsCount;
  String? createdAt;

  Data(
      {this.sosId,
      this.nearbyUsersCount,
      this.emergencyContactsCount,
      this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    sosId = json['sosId'];
    nearbyUsersCount = json['nearbyUsersCount'];
    emergencyContactsCount = json['emergencyContactsCount'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sosId'] = this.sosId;
    data['nearbyUsersCount'] = this.nearbyUsersCount;
    data['emergencyContactsCount'] = this.emergencyContactsCount;
    data['createdAt'] = this.createdAt;
    return data;
  }
}
