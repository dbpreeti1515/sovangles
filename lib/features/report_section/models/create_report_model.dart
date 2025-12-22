class CreateReportModel {
  bool? status;
  String? message;
  CreateReportData? data;

  CreateReportModel({this.status, this.message, this.data});

  CreateReportModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? CreateReportData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class CreateReportData {
  String? category;
  List<String>? incidentType;
  String? incidentArea;
  String? description;
  List<PhotoEvidence>? photoEvidence;
  Location? location;
  int? likes;
  int? dislikes;
  String? sId;
  String? createdAt;
  String? updatedAt;
  int? iV;

  CreateReportData({
    this.category,
    this.incidentType,
    this.incidentArea,
    this.description,
    this.photoEvidence,
    this.location,
    this.likes,
    this.dislikes,
    this.sId,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  CreateReportData.fromJson(Map<String, dynamic> json) {
    category = json['category'];
    incidentType = json['incidentType'].cast<String>();
    incidentArea = json['incidentArea'];
    description = json['description'];
    if (json['photoEvidence'] != null) {
      photoEvidence = <PhotoEvidence>[];
      json['photoEvidence'].forEach((v) {
        photoEvidence!.add(PhotoEvidence.fromJson(v));
      });
    }
    location = json['location'] != null
        ? Location.fromJson(json['location'])
        : null;
    likes = json['likes'];
    dislikes = json['dislikes'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['category'] = category;
    data['incidentType'] = incidentType;
    data['incidentArea'] = incidentArea;
    data['description'] = description;
    if (photoEvidence != null) {
      data['photoEvidence'] = photoEvidence!.map((v) => v.toJson()).toList();
    }
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['likes'] = likes;
    data['dislikes'] = dislikes;
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class PhotoEvidence {
  String? url;
  String? key;
  String? fileName;
  String? mimeType;
  int? sizeBytes;

  PhotoEvidence({
    this.url,
    this.key,
    this.fileName,
    this.mimeType,
    this.sizeBytes,
  });

  PhotoEvidence.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    key = json['key'];
    fileName = json['fileName'];
    mimeType = json['mimeType'];
    sizeBytes = json['sizeBytes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['key'] = key;
    data['fileName'] = fileName;
    data['mimeType'] = mimeType;
    data['sizeBytes'] = sizeBytes;
    return data;
  }
}

class Location {
  String? type;
  List<double>? coordinates;

  Location({this.type, this.coordinates});

  Location.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    coordinates = json['coordinates'].cast<double>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['coordinates'] = coordinates;
    return data;
  }
}
