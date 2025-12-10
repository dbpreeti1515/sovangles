class SignUpModel {
  bool? success;
  String? message;
  SignUpData? user;

  SignUpModel({this.success, this.message, this.user});

  SignUpModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    user = json['user'] != null ? SignUpData.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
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

  SignUpData({this.id, this.fullName, this.email, this.phoneNo, this.isVerified});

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
