class CreateSessionModel {
  bool? success;
  String? verificationUrl;
  String? sessionId;

  CreateSessionModel({this.success, this.verificationUrl, this.sessionId});

  CreateSessionModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    verificationUrl = json['verificationUrl'];
    sessionId = json['sessionId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['verificationUrl'] = verificationUrl;
    data['sessionId'] = sessionId;
    return data;
  }
}
