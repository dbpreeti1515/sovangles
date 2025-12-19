class IncidentTypeModel {
  bool? success;
  String? message;
  List<IncidentTypesData>? data;

  IncidentTypeModel({this.success, this.message, this.data});

  IncidentTypeModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <IncidentTypesData>[];
      json['data'].forEach((v) {
        data!.add(IncidentTypesData.fromJson(v));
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

class IncidentTypesData {
  String? sId;
  String? name;
  String? icon;
  String? image;

  IncidentTypesData({this.sId, this.name, this.icon, this.image});

  IncidentTypesData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    icon = json['icon'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['icon'] = icon;
    data['image'] = image;
    return data;
  }
}
