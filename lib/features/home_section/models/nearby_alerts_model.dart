class NearbyAlertsModel {
  final bool status;
  final List<NearbyAlertItem> data;

  NearbyAlertsModel({required this.status, required this.data});

  factory NearbyAlertsModel.fromJson(Map<String, dynamic> json) =>
      NearbyAlertsModel(
        status: json["status"] ?? false,
        data: (json["data"] as List<dynamic>)
            .map((e) => NearbyAlertItem.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": data.map((e) => e.toJson()).toList(),
  };
}

// -------------------------------------------------

class NearbyAlertItem {
  final String id;
  final AlertUser user;
  final String status;
  final List<dynamic> helpers;
  final int nearbyUsersCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int v;

  NearbyAlertItem({
    required this.id,
    required this.user,
    required this.status,
    required this.helpers,
    required this.nearbyUsersCount,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory NearbyAlertItem.fromJson(Map<String, dynamic> json) =>
      NearbyAlertItem(
        id: json["_id"],
        user: AlertUser.fromJson(json["user"]),
        status: json["status"],
        helpers: json["helpers"] ?? [],
        nearbyUsersCount: json["nearbyUsersCount"] ?? 0,
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "user": user.toJson(),
    "status": status,
    "helpers": helpers,
    "nearbyUsersCount": nearbyUsersCount,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "__v": v,
  };
}

// -------------------------------------------------

class AlertUser {
  final AlertLocation location;
  final String id;
  final String fullName;

  AlertUser({required this.location, required this.id, required this.fullName});

  factory AlertUser.fromJson(Map<String, dynamic> json) => AlertUser(
    location: AlertLocation.fromJson(json["location"]),
    id: json["_id"],
    fullName: json["fullName"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "location": location.toJson(),
    "_id": id,
    "fullName": fullName,
  };
}

// -------------------------------------------------

class AlertLocation {
  final String type;
  final List<double> coordinates;
  final String fullAddress;

  AlertLocation({
    required this.type,
    required this.coordinates,
    required this.fullAddress,
  });

  factory AlertLocation.fromJson(Map<String, dynamic> json) => AlertLocation(
    type: json["type"],
    coordinates: List<double>.from(
      (json["coordinates"] as List).map((e) => e.toDouble()),
    ),
    fullAddress: json["fullAddress"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "coordinates": coordinates,
    "fullAddress": fullAddress,
  };
}
