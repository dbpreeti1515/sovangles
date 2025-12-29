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

  SendSosData({this.countOfNearbyUsers});

  SendSosData.fromJson(Map<String, dynamic> json) {
    countOfNearbyUsers = json['countOfNearbyUsers'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['countOfNearbyUsers'] = countOfNearbyUsers;
    return data;
  }
}
