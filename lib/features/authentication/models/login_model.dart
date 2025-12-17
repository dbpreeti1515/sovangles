class LoginModel {
  bool? status;
  String? message;
  String? token;
  LoginData? data;

  LoginModel({this.status, this.message, this.token, this.data});

  LoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    token = json['token'];
    data = json['data'] != null ? LoginData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['token'] = token;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class LoginData {
  String? id;
  String? fullName;
  String? email;
  String? phoneNo;
  bool? isVerified;
  List<String>? deviceToken;
  bool? identityVerified;

  LoginData({
    this.id,
    this.fullName,
    this.email,
    this.phoneNo,
    this.isVerified,
    this.deviceToken,
    this.identityVerified,
  });

  LoginData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['fullName'];
    email = json['email'];
    phoneNo = json['phoneNo'];
    isVerified = json['isVerified'];
    deviceToken = json['deviceToken'].cast<String>();
    identityVerified = json['identityVerified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullName'] = fullName;
    data['email'] = email;
    data['phoneNo'] = phoneNo;
    data['isVerified'] = isVerified;
    data['deviceToken'] = deviceToken;
    data['identityVerified'] = identityVerified;
    return data;
  }
}
