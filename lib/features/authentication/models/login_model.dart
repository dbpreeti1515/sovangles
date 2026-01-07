import 'package:sovangels/features/home_section/models/user_overview_model.dart';

class LoginModel {
  bool? status;
  String? message;
  String? token;
  LoginData? data;

  LoginModel({this.status, this.message, this.token, this.data});

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      token: json['token'] as String?,
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }
}

class LoginData {
  String? id;
  String? fullName;
  String? email;
  String? phoneNo;
  bool? isVerified;
  List<String> deviceToken;
  IdentityVerification? identityVerification;

  LoginData({
    this.id,
    this.fullName,
    this.email,
    this.phoneNo,
    this.isVerified,
    this.deviceToken = const [],
    this.identityVerification,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      id: json['id']?.toString(),
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      phoneNo: json['phoneNo'] as String?,
      isVerified: json['isVerified'] as bool?,

      /// ✅ SAFE + CLEAN parsing (filters junk values)
      deviceToken:
          (json['deviceToken'] as List?)
              ?.whereType<String>()
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          [],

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
