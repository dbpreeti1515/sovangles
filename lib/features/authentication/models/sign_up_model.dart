class SignUpModel {
  bool? status;
  String? message;
  SignUpData? user;

  SignUpModel({this.status, this.message, this.user});

  SignUpModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    user = json['user'] != null ? SignUpData.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class SignUpData {
  String? id;
  String? fullName;
  String? email;
  String? phoneNo;
  bool? isVerified;

  SignUpData({
    this.id,
    this.fullName,
    this.email,
    this.phoneNo,
    this.isVerified,
  });

  SignUpData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['fullName'];
    email = json['email'];
    phoneNo = json['phoneNo'];
    isVerified = json['isVerified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullName'] = fullName;
    data['email'] = email;
    data['phoneNo'] = phoneNo;
    data['isVerified'] = isVerified;
    return data;
  }
}
