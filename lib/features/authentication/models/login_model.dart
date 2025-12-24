class LoginModel {
  bool? status;
  String? message;
  String? token;
  LoginData? data;

  LoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    token = json['token'];
    data = json['data'] != null ? LoginData.fromJson(json['data']) : null;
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
    id = json['id']?.toString();
    fullName = json['fullName'];
    email = json['email'];
    phoneNo = json['phoneNo'];
    isVerified = json['isVerified'];

    /// ✅ SAFE parsing
    deviceToken = json['deviceToken'] != null
        ? List<String>.from(json['deviceToken'])
        : [];

    identityVerified = json['identityVerified'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phoneNo': phoneNo,
      'isVerified': isVerified,
      'deviceToken': deviceToken,
      'identityVerified': identityVerified,
    };
  }
}
