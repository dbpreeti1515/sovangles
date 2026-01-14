class SendSosModel {
  bool? status;
  String? message;
  SendSosData? data;

  SendSosModel({this.status, this.message, this.data});

  SendSosModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? SendSosData.fromJson(json['data']) : null;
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

class SendSosData {
  int? countOfNearbyUsers;
  String? sosId;

  SendSosData({this.countOfNearbyUsers, this.sosId});

  SendSosData.fromJson(Map<String, dynamic> json) {
    countOfNearbyUsers = json['countOfNearbyUsers'];
     sosId = json['sosId'];
  }
  
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['countOfNearbyUsers'] = countOfNearbyUsers;
    data['sosId'] = sosId;
    return data;
  }
}
