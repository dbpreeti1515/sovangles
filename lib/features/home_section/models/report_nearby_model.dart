class ReportNearbyModel {
  bool? success;
  String? message;
  List<ReportNearbyData>? data;

  ReportNearbyModel({this.success, this.message, this.data});

  ReportNearbyModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ReportNearbyData>[];
      json['data'].forEach((v) {
        data!.add(ReportNearbyData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReportNearbyData {
  String? sId;
  double? lng;
  double? lat;

  ReportNearbyData({this.sId, this.lng, this.lat});

  ReportNearbyData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    final dynamic lngValue = json['lng'];
    final dynamic latValue = json['lat'];
    
    if (lngValue != null) {
      lng = lngValue is double ? lngValue : (lngValue as num).toDouble();
    }
    if (latValue != null) {
      lat = latValue is double ? latValue : (latValue as num).toDouble();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['lng'] = lng;
    data['lat'] = lat;
    return data;
  }
}

