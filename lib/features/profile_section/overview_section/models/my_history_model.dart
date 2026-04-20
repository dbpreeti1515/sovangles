class MyHistoryModel {
  final bool? status;
  final String? message;
  final List<ReportData>? data;
  final Pagination? pagination;

  MyHistoryModel({this.status, this.message, this.data, this.pagination});

  factory MyHistoryModel.fromJson(Map<String, dynamic> json) {
    return MyHistoryModel(
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List?)
          ?.map((e) => ReportData.fromJson(e))
          .toList(),
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }
}

class ReportData {
  final String? id;
  final String? category;
  final List<IncidentType>? incidentType;
  final String? incidentArea;
  final String? description;
  final List<dynamic>? photoEvidence;
  final String? status;
  final Location? location;
  final int? likes;
  final int? dislikes;
  final String? createdAt;
  final String? updatedAt;

  ReportData({
    this.id,
    this.category,
    this.incidentType,
    this.incidentArea,
    this.description,
    this.photoEvidence,
    this.status,
    this.location,
    this.likes,
    this.dislikes,
    this.createdAt,
    this.updatedAt,
  });

  factory ReportData.fromJson(Map<String, dynamic> json) {
    return ReportData(
      id: json['_id'],
      category: json['category'],
      incidentType: (json['incidentType'] as List?)
          ?.map((e) => IncidentType.fromJson(e))
          .toList(),
      incidentArea: json['incidentArea'],
      description: json['description'],
      photoEvidence: json['photoEvidence'],
      status: json['status'],
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
      likes: json['likes'],
      dislikes: json['dislikes'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
}

class IncidentType {
  final String? id;
  final String? name;
  final String? icon;

  IncidentType({this.id, this.name, this.icon});

  factory IncidentType.fromJson(Map<String, dynamic> json) {
    return IncidentType(
      id: json['_id'],
      name: json['name'],
      icon: json['icon'],
    );
  }
}

class Location {
  final String? type;
  final List<double>? coordinates;

  Location({this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      type: json['type'],
      coordinates: (json['coordinates'] as List?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
    );
  }
}

class Pagination {
  final int? totalRecords;
  final int? totalPages;
  final int? currentPage;
  final int? limit;

  Pagination({
    this.totalRecords,
    this.totalPages,
    this.currentPage,
    this.limit,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      totalRecords: json['totalRecords'],
      totalPages: json['totalPages'],
      currentPage: json['currentPage'],
      limit: json['limit'],
    );
  }
}
