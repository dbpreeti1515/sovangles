class EmergencyContactModel {
  String name;
  String relation;
  String phoneNumber;

  EmergencyContactModel({
    required this.name,
    required this.relation,
    required this.phoneNumber,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      name: json['name'] as String,
      relation: json['relation'] as String,
      phoneNumber: json['phoneNumber'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'relation': relation, 'phoneNumber': phoneNumber};
  }
}
