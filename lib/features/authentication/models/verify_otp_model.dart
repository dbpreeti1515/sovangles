  import 'package:sovangels/features/home_section/models/user_overview_model.dart';

class VerifyOtpModel {
  final bool status;
  final String message;
  final String token;
  final VerifyOtpData data;

  VerifyOtpModel({
    required this.status,
    required this.message,
    required this.token,
    required this.data,
  });

  factory VerifyOtpModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      token: json['token'] ?? '',
      data: VerifyOtpData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'token': token,
      'data': data.toJson(),
    };
  }
}

class VerifyOtpData {
  final String id;
  final String fullName;
  final String email;
  final String phoneNo;
  final bool isVerified;
  List<String>? deviceToken;
  IdentityVerification? identityVerification;

  VerifyOtpData({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNo,
    required this.isVerified,
    this.deviceToken,
    this.identityVerification,
  });

  factory VerifyOtpData.fromJson(Map<String, dynamic> json) {
    return VerifyOtpData(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNo: json['phoneNo'] ?? '',
      isVerified: json['isVerified'] ?? false,
      deviceToken: json['deviceToken'] != null
          ? List<String>.from(json['deviceToken'])
          : null,
      identityVerification: json['identityVerification'] != null
          ? IdentityVerification.fromJson(json['identityVerification'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phoneNo': phoneNo,
      'isVerified': isVerified,
      'deviceToken': deviceToken,
      'identityVerification': identityVerification?.toJson(),
    };
  }
}
