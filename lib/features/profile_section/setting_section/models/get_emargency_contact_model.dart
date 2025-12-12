class GetEmergencyContactModel {
  bool? status;
  String? message;
  List<GetEmergencyContactData>? data;

  GetEmergencyContactModel({this.status, this.message, this.data});

  GetEmergencyContactModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <GetEmergencyContactData>[];
      json['data'].forEach((v) {
        data!.add(GetEmergencyContactData.fromJson(v));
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

class GetEmergencyContactData {
  String? sId;
  String? name;
  String? phoneNo;
  String? relationship;

  GetEmergencyContactData({
    this.sId,
    this.name,
    this.phoneNo,
    this.relationship,
  });

  GetEmergencyContactData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    phoneNo = json['phoneNo'];
    relationship = json['relationship'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['phoneNo'] = phoneNo;
    data['relationship'] = relationship;
    return data;
  }
}
