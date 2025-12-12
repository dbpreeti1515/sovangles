class UpdateProfileModel {
  bool? status;
  String? message;
  bool? verifyPhoneNumber;
  Data? data;

  UpdateProfileModel({
    this.status,
    this.message,
    this.verifyPhoneNumber,
    this.data,
  });

  UpdateProfileModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    verifyPhoneNumber = json['verifyPhoneNumber'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['verifyPhoneNumber'] = verifyPhoneNumber;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? sId;
  String? fullName;
  String? phoneNo;
  String? email;
  String? profilePicture;

  Data({
    this.sId,
    this.fullName,
    this.phoneNo,
    this.email,
    this.profilePicture,
  });

  Data.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    phoneNo = json['phoneNo'];
    email = json['email'];
    profilePicture = json['profilePicture'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['fullName'] = fullName;
    data['phoneNo'] = phoneNo;
    data['email'] = email;
    data['profilePicture'] = profilePicture;
    return data;
  }
}
